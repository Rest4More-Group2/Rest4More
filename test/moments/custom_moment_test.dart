import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rest4more/data/database/enums.dart';
import 'package:rest4more/data/moments/custom_moments.dart';
import 'package:rest4more/data/moments/moment_blocking.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/data/moments/session_runner.dart';
import 'package:rest4more/data/repositories/block_profile_repository.dart';
import 'package:rest4more/data/repositories/custom_moment_repository.dart';
import 'package:rest4more/data/repositories/focus_session_repository.dart';
import 'package:rest4more/data/sync/sync_tables.dart';

import '../data/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('grenzen', () {
    test('een naam is verplicht, wordt bijgesneden en is hooguit 30 tekens',
        () {
      expect(CustomMomentLimits.cleanName(''), isNull);
      expect(CustomMomentLimits.cleanName('   '), isNull);
      expect(CustomMomentLimits.cleanName('  Study  '), 'Study');
      expect(CustomMomentLimits.cleanName('x' * 40), 'x' * 30);
    });

    test('een lege omschrijving wordt null, een lange wordt ingekort', () {
      expect(CustomMomentLimits.cleanDescription(null), isNull);
      expect(CustomMomentLimits.cleanDescription('  '), isNull);
      expect(CustomMomentLimits.cleanDescription('y' * 130), 'y' * 120);
    });

    test('de duur blijft tussen 1 minuut en 2 uur', () {
      expect(CustomMomentLimits.clampMinutes(0), 1);
      expect(CustomMomentLimits.clampMinutes(75), 75);
      expect(CustomMomentLimits.clampMinutes(121), 120);
    });
  });

  group('duurrollen', () {
    const min = CustomMomentLimits.minMinutes;
    const max = CustomMomentLimits.maxMinutes;

    test('uren lopen tot en met de grens', () {
      expect(durationHourOptions(maxMinutes: max), [0, 1, 2]);
      expect(durationHourOptions(maxMinutes: 240), [0, 1, 2, 3, 4]);
    });

    test('minuten per minuut; 0 uur begint bij 1 minuut', () {
      expect(
        durationMinuteOptions(0, minMinutes: min, maxMinutes: max),
        [for (var m = 1; m < 60; m++) m],
      );
      expect(
        durationMinuteOptions(1, minMinutes: min, maxMinutes: max),
        [for (var m = 0; m < 60; m++) m],
      );
    });

    test('op 2 uur staan de minuten vast op 00', () {
      expect(durationMinuteOptions(2, minMinutes: min, maxMinutes: max), [0]);
      expect(
        durationFromWheels(2, 45, minMinutes: min, maxMinutes: max),
        120,
      );
      expect(durationFromWheels(0, 0, minMinutes: min, maxMinutes: max), 1);
      expect(durationFromWheels(1, 15, minMinutes: min, maxMinutes: max), 75);
    });
  });

  group('opslag', () {
    test('aanmaken bewaart alles en een eigen profiel met de apps', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final repo = CustomMomentRepository(db);
      final m = await repo.create(
        const CustomMomentDraft(
          name: '  Study wind-down ',
          description: '',
          icon: CustomMomentIcon.headphones,
          minutes: 75,
          androidPackages: {'b.app', 'a.app'},
        ),
      );
      expect(m.name, 'Study wind-down');
      expect(m.description, isNull);
      expect(m.icon, CustomMomentIcon.headphones);
      expect(m.minutes, 75);

      final profile = await BlockProfileRepository(db).findById(
        m.blockProfileId,
      );
      expect(MomentProfileService.androidPackages(profile), {'a.app', 'b.app'});
      // De naam van het moment gaat niet mee met het gesynchroniseerde
      // profiel.
      expect(profile!.name, MomentKind.custom.profileName);
    });

    test('zonder naam wordt niets bewaard', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final repo = CustomMomentRepository(db);
      await expectLater(
        repo.create(const CustomMomentDraft(name: ' ')),
        throwsA(isA<CustomMomentNameError>()),
      );
      expect(await db.select(db.customMoments).get(), isEmpty);
      expect(await db.select(db.blockProfiles).get(), isEmpty);
    });

    test('nieuwe momenten komen onderaan', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final clock = TestClock(DateTime(2026, 12, 1, 9));
      final repo = CustomMomentRepository(db, now: clock.call);
      await repo.create(const CustomMomentDraft(name: 'Eerste'));
      clock.advance(const Duration(minutes: 1));
      await repo.create(const CustomMomentDraft(name: 'Tweede'));
      final names = (await repo.watchAll().first).map((m) => m.name);
      expect(names, ['Eerste', 'Tweede']);
    });

    test('aanpassen verandert het moment en zijn apps', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final repo = CustomMomentRepository(db);
      final m = await repo.create(
        const CustomMomentDraft(name: 'Oud', androidPackages: {'a.app'}),
      );
      final updated = await repo.update(
        m.id,
        const CustomMomentDraft(
          name: 'Nieuw',
          description: 'Na het leren',
          icon: CustomMomentIcon.moon,
          minutes: 120,
          androidPackages: {'c.app'},
        ),
      );
      expect(updated.name, 'Nieuw');
      expect(updated.description, 'Na het leren');
      expect(updated.icon, CustomMomentIcon.moon);
      expect(updated.minutes, 120);
      expect(updated.blockProfileId, m.blockProfileId);
      final profile =
          await BlockProfileRepository(db).findById(m.blockProfileId);
      expect(MomentProfileService.androidPackages(profile), {'c.app'});
    });

    test('verwijderen is zacht en laat eerdere sessies staan', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final repo = CustomMomentRepository(db);
      final m = await repo.create(const CustomMomentDraft(name: 'Weg'));
      await FocusSessionRepository(db).recordFinished(
        mode: MomentKind.custom.name,
        source: SessionSource.manual,
        platform: SessionPlatform.android,
        startedAt: DateTime(2026, 12, 1, 20),
        endedAt: DateTime(2026, 12, 1, 20, 30),
        outcome: SessionOutcome.completed,
      );

      await repo.softDelete(m.id);
      expect(await repo.watchAll().first, isEmpty);
      expect(await repo.find(m.id), isNull);
      expect(await BlockProfileRepository(db).findById(m.blockProfileId),
          isNull);
      expect(await db.select(db.focusSessions).get(), hasLength(1));
    });

    test('eigen momenten gaan niet mee met de sync', () {
      final db = memoryDb();
      addTearDown(db.close);
      final names = syncTableSpecs(db).map((t) => t.name);
      expect(names, isNot(contains('custom_moments')));
    });
  });

  group('blokkeren en starten', () {
    const channel = MethodChannel('test/custom');
    late List<MethodCall> calls;

    setUp(() {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
    });

    test('Android: een eigen moment blokkeert alleen zijn eigen apps',
        () async {
      final db = memoryDb();
      addTearDown(db.close);
      final service =
          MomentProfileService(BlockProfileRepository(db), IosSelectionStore(db));
      await service.saveAndroidPackages(MomentKind.focus, {'focus.app'});
      final m = await CustomMomentRepository(db).create(
        const CustomMomentDraft(name: 'Mijn', androidPackages: {'own.app'}),
      );
      await MomentBlocking(
        service,
        channel: channel,
        isAndroid: true,
        isIos: false,
      ).setBlocking(MomentKind.custom, true, profileId: m.blockProfileId);
      expect(calls.first.method, 'setBlockedPackages');
      expect(calls.first.arguments['blockedPackages'], ['own.app']);
    });

    test('iOS: een eigen moment stuurt zijn eigen selectie', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final service =
          MomentProfileService(BlockProfileRepository(db), IosSelectionStore(db));
      await service.saveIosSelection(MomentKind.focus, Uint8List.fromList([1]));
      final m = await CustomMomentRepository(db).create(
        CustomMomentDraft(name: 'Mijn', iosSelection: Uint8List.fromList([7])),
      );
      await MomentBlocking(
        service,
        channel: channel,
        isAndroid: false,
        isIos: true,
      ).setBlocking(MomentKind.custom, true, profileId: m.blockProfileId);
      final args = calls.single.arguments as Map;
      expect(args['selection'], [7]);
    });

    test('een eigen moment start als sessie met zijn profiel', () async {
      final db = memoryDb();
      addTearDown(db.close);
      final service =
          MomentProfileService(BlockProfileRepository(db), IosSelectionStore(db));
      final m = await CustomMomentRepository(db).create(
        const CustomMomentDraft(
          name: 'Mijn',
          minutes: 75,
          androidPackages: {'own.app'},
        ),
      );
      final runner = SessionRunner(
        FocusSessionRepository(db),
        MomentBlocking(
          service,
          channel: channel,
          isAndroid: true,
          isIos: false,
        ),
        platform: SessionPlatform.android,
      );
      final running = await runner.start(
        kind: MomentKind.custom,
        minutes: m.minutes,
        blockProfileId: m.blockProfileId,
      );
      expect(running.kind, MomentKind.custom);
      expect(running.blockProfileId, m.blockProfileId);
      expect(running.planned, const Duration(minutes: 75));
      expect(calls.first.arguments['blockedPackages'], ['own.app']);

      final row = await db.select(db.focusSessions).getSingle();
      expect(row.mode, 'custom');
      expect(row.blockProfileId, m.blockProfileId);

      // Na een herstart wordt dezelfde sessie teruggevonden.
      final again = await runner.current();
      expect(again!.blockProfileId, m.blockProfileId);
      await runner.end(again, early: true);
      expect(
        (await db.select(db.focusSessions).getSingle()).outcome,
        SessionOutcome.stoppedEarly,
      );
    });
  });
}
