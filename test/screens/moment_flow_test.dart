import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rest4more/data/database/enums.dart';
import 'package:rest4more/data/moments/moment_blocking.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/data/moments/session_runner.dart';
import 'package:rest4more/data/repositories/custom_moment_repository.dart';
import 'package:rest4more/data/repositories/focus_session_repository.dart';
import 'package:rest4more/providers/database_providers.dart';
import 'package:rest4more/providers/repository_providers.dart';
import 'package:rest4more/screens/moments_screen.dart';
import 'package:rest4more/screens/session_run_screen.dart';
import 'package:rest4more/screens/session_setup_screen.dart';

import '../data/test_support.dart';
import 'onboarding_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('test/flow');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => null);
  });

  screenTest('elk moment opent hetzelfde openingsscherm', (tester) async {
    for (final entry in {
      'Focus': 'Start Focus',
      'Reading': 'Start Reading',
      'Evening': 'Plan your evening',
      'Morning': 'Plan your morning',
      'Fixed time window': 'Plan your window',
    }.entries) {
      await pumpScreen(tester, const MomentsScreen());
      await tester.ensureVisible(
          find.widgetWithText(TextButton, 'Begin').at(_index(entry.key)));
      await tester.tap(
          find.widgetWithText(TextButton, 'Begin').at(_index(entry.key)));
      await tester.pumpAndSettle();
      expect(find.text('A GENTLE REMINDER'), findsOneWidget, reason: entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      expect(find.text('Moments'), findsOneWidget, reason: entry.key);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  screenTest('het vaste tijdvenster gaat via het openingsscherm naar de '
      'instellingen', (tester) async {
    await pumpScreen(tester, const MomentsScreen());
    final begin = find.widgetWithText(TextButton, 'Begin').at(3);
    await tester.ensureVisible(begin);
    await tester.tap(begin);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan your window'));
    await tester.pump();
    // Het plan komt uit de database; die heeft echte tijd nodig.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Fixed time window'), findsOneWidget);
    expect(find.text('Times per day'), findsOneWidget);
    expect(find.text('Pause with my tag'), findsOneWidget);
    expect(find.text('Save window'), findsOneWidget);
  });

  screenTest('Focus en Reading hebben geen NFC meer in de weg', (tester) async {
    await pumpScreen(tester, const MomentsScreen());
    await tester.tap(find.widgetWithText(TextButton, 'Begin').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Focus'));
    await tester.pumpAndSettle();
    // De instellingen van de timer, niet het NFC-prototype.
    expect(find.text('How long'), findsOneWidget);
    expect(find.textContaining('NFC'), findsNothing);
    expect(find.textContaining('tag'), findsNothing);
  });

  screenTest('de lopende sessie telt af, vraagt om bevestiging en logt '
      'stoppedEarly', (tester) async {
    final db = memoryDb();
    addTearDown(db.close);
    final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)]);
    addTearDown(container.dispose);
    final runner = SessionRunner(
      FocusSessionRepository(db),
      MomentBlocking(container.read(momentProfileServiceProvider),
          channel: channel, isAndroid: true, isIos: false),
      platform: SessionPlatform.android,
    );
    final profile = await tester
        .runAsync(() => container.read(momentProfileServiceProvider).ensure(MomentKind.focus));

    await pumpScreen(
      tester,
      UncontrolledProviderScope(
        container: ProviderContainer(overrides: [
          databaseProvider.overrideWithValue(db),
          sessionRunnerProvider.overrideWithValue(runner),
        ]),
        child: SessionRunScreen(
          setup: FocusSetup(
            kind: SessionKind.focus,
            minutes: 25,
            blockProfileId: profile!.id,
          ),
        ),
      ),
      db: db,
    );
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('End early'), findsOneWidget);
    expect(find.textContaining('24:'), findsOneWidget);
    expect(find.textContaining('Your apps are set aside until'), findsOneWidget);

    // Eerder stoppen opent het pauzescherm; de knoppen gaan pas na 5 s open.
    await tester.tap(find.text('End early'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Take a moment to breathe'), findsOneWidget);
    await tester.tap(find.text('Keep going'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('Take a moment to breathe'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();
    expect(find.text('End early'), findsOneWidget, reason: 'bleef doorlopen');
    expect(find.textContaining('Your apps are set aside until'), findsOneWidget);
    final running =
        await tester.runAsync(() => db.select(db.focusSessions).get());
    expect(running!.single.endedAt, isNull, reason: 'sessie loopt nog');

    await tester.tap(find.text('End early'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.tap(find.text('End session'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // Daarna de optionele vraag waarom, met een reden die lokaal blijft.
    expect(find.text('End this moment early?'), findsOneWidget);
    await tester.tap(find.text('A notification'));
    await tester.pump();
    await tester.tap(find.text('End moment'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Session ended'), findsOneWidget);
    final rows = await tester.runAsync(() => db.select(db.focusSessions).get());
    expect(rows!.single.outcome, SessionOutcome.stoppedEarly);
    final reasons =
        await tester.runAsync(() => db.select(db.sessionEndReasons).get());
    expect(reasons!.single.sessionId, rows.single.id);
    expect(reasons.single.reason, EndReason.notification);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  screenTest('een eigen moment loopt met zijn eigen naam en apps',
      (tester) async {
    final db = memoryDb();
    addTearDown(db.close);
    final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)]);
    addTearDown(container.dispose);
    final runner = SessionRunner(
      FocusSessionRepository(db),
      MomentBlocking(container.read(momentProfileServiceProvider),
          channel: channel, isAndroid: true, isIos: false),
      platform: SessionPlatform.android,
    );
    final moment = (await tester.runAsync(
      () => CustomMomentRepository(db).create(
        const CustomMomentDraft(
          name: 'Study wind-down',
          minutes: 75,
          androidPackages: {'own.app'},
        ),
      ),
    ))!;

    await pumpScreen(
      tester,
      UncontrolledProviderScope(
        container: ProviderContainer(overrides: [
          databaseProvider.overrideWithValue(db),
          sessionRunnerProvider.overrideWithValue(runner),
        ]),
        child: SessionRunScreen(custom: moment),
      ),
      db: db,
    );
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Study wind-down'), findsOneWidget);
    expect(find.text('End early'), findsOneWidget);
    final rows = await tester.runAsync(() => db.select(db.focusSessions).get());
    expect(rows!.single.mode, 'custom');
    expect(rows.single.blockProfileId, moment.blockProfileId);
    expect(rows.single.plannedSeconds, 75 * 60);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

/// Volgorde van de kaarten op het Moments-scherm: Focus, Reading, Tag, het
/// vaste tijdvenster, Evening, Morning.
int _index(String title) => switch (title) {
      'Focus' => 0,
      'Reading' => 1,
      'Fixed time window' => 3,
      'Evening' => 4,
      'Morning' => 5,
      _ => throw ArgumentError(title),
    };
