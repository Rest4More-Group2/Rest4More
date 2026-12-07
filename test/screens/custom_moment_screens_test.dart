import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rest4more/data/database/app_database.dart';
import 'package:rest4more/data/database/enums.dart';
import 'package:rest4more/data/repositories/custom_moment_repository.dart';
import 'package:rest4more/data/repositories/focus_session_repository.dart';
import 'package:rest4more/screens/custom_moment_detail_screen.dart';
import 'package:rest4more/screens/custom_moment_form_screen.dart';
import 'package:rest4more/screens/moment_app_picker_screen.dart';
import 'package:rest4more/data/moments/moment_profiles.dart';
import 'package:rest4more/screens/moments_screen.dart';

import '../data/test_support.dart';
import 'duration_test_support.dart';
import 'onboarding_test_support.dart';
import 'progress_test_support.dart' show pumpProgress;

/// Opent [screen] vanaf een lege pagina, zodat terug en bewaren echt sluiten.
class _Host extends StatelessWidget {
  const _Host(this.screen, {this.onResult});

  final Widget screen;
  final ValueChanged<Object?>? onResult;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async {
              final result = await Navigator.of(context).push<Object?>(
                MaterialPageRoute<Object?>(builder: (_) => screen),
              );
              onResult?.call(result);
            },
            child: const Text('open'),
          ),
        ),
      );
}

Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

Finder get _name => find.byKey(const ValueKey('custom-moment-name'));
Finder get _description =>
    find.byKey(const ValueKey('custom-moment-description'));

bool _saveEnabled(WidgetTester tester) => tester
    .widget<FilledButton>(
      find.ancestor(
        of: find.text('Save moment'),
        matching: find.byType(FilledButton),
      ),
    )
    .enabled;

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<List<CustomMoment>> _moments(WidgetTester tester, AppDatabase db) async =>
    (await tester.runAsync(() => CustomMomentRepository(db).watchAll().first))!;

void main() {
  group('formulier', () {
    screenTest('zonder naam kan er niet bewaard worden, met een melding',
        (tester) async {
      await pumpScreen(tester, const CustomMomentFormScreen(isIos: false));
      expect(find.text('New moment'), findsOneWidget);
      expect(find.text('0/30'), findsOneWidget);
      expect(find.text('0/120'), findsOneWidget);
      expect(_saveEnabled(tester), isFalse);
      // De fout staat er pas als de naam is aangeraakt.
      expect(find.text('Give your moment a name to save it.'), findsNothing);

      await tester.enterText(_name, 'Stu');
      await tester.pump();
      expect(_saveEnabled(tester), isTrue);
      expect(find.text('3/30'), findsOneWidget);

      await tester.enterText(_name, '   ');
      await tester.pump();
      expect(_saveEnabled(tester), isFalse);
      expect(find.text('Give your moment a name to save it.'), findsOneWidget);
    });

    screenTest('de naam stopt bij 30 tekens, de omschrijving bij 120',
        (tester) async {
      await pumpScreen(tester, const CustomMomentFormScreen(isIos: false));
      await tester.enterText(_name, 'x' * 40);
      await tester.enterText(_description, 'y' * 140);
      await tester.pump();
      expect(find.text('30/30'), findsOneWidget);
      expect(find.text('120/120'), findsOneWidget);
    });

    screenTest('bewaren legt naam, icoon, duur en omschrijving vast',
        (tester) async {
      Object? result;
      final db = await pumpScreen(
        tester,
        _Host(
          const CustomMomentFormScreen(isIos: false),
          onResult: (r) => result = r,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.enterText(_name, ' Study wind-down ');
      await tester.enterText(_description, 'Put the laptop away.');
      await tester.pump();
      await _tapVisible(tester, find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Moon',
        ));
      await _tapVisible(tester, find.text('45 min'));
      // 30 minuten is de standaard; 45 is nu gekozen.
      await _tapVisible(tester, find.text('Save moment'));
      await _wait(tester);

      expect(find.text('New moment'), findsNothing);
      final saved = (await _moments(tester, db)).single;
      expect(saved.name, 'Study wind-down');
      expect(saved.description, 'Put the laptop away.');
      expect(saved.icon, CustomMomentIcon.moon);
      expect(saved.minutes, 45);
      expect((result as CustomMoment?)?.id, saved.id);
    });

    screenTest('Custom opent de rollen; annuleren houdt de oude duur',
        (tester) async {
      final db = await pumpScreen(
        tester,
        _Host(const CustomMomentFormScreen(isIos: false)),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(_name, 'Wheels');
      await tester.pump();

      await _tapVisible(tester, find.text('Custom'));
      expect(find.text('How long?'), findsOneWidget);
      await scrollWheel(tester, 'Minutes', 5);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(find.text('How long?'), findsNothing);
      // Geen eigen duur gekozen: geen duurveld, 30 minuten blijft.
      expect(find.text('Change'), findsNothing);

      await _tapVisible(tester, find.text('Custom'));
      await scrollWheel(tester, 'Hours', 1);
      await scrollWheel(tester, 'Minutes', -15);
      await tester.tap(find.text('Set 1 h 15 min'));
      await tester.pumpAndSettle();
      expect(find.text('1 h 15 min'), findsOneWidget);

      await _tapVisible(tester, find.text('Save moment'));
      await _wait(tester);
      expect((await _moments(tester, db)).single.minutes, 75);
    });

    screenTest('weggaan met wijzigingen vraagt eerst', (tester) async {
      await pumpScreen(tester, _Host(const CustomMomentFormScreen(isIos: false)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Zonder wijzigingen gaat Cancel meteen terug.
      await _tapVisible(tester, find.text('Cancel'));
      expect(find.text('New moment'), findsNothing);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(_name, 'Half af');
      await tester.pump();
      await _tapVisible(tester, find.text('Cancel'));
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('New moment'), findsOneWidget);

      await _tapVisible(tester, find.text('Cancel'));
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('New moment'), findsNothing);
    });

    testWidgets('bij grote letters loopt niets buiten beeld', (tester) async {
      await pumpProgress(
        tester,
        const CustomMomentFormScreen(isIos: false),
        textScale: 2,
        size: const Size(390, 3000),
      );
      await tester.enterText(_name, 'Study wind-down');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('lijst en detail', () {
    screenTest('Moments toont de vaste momenten, jouw momenten en Create',
        (tester) async {
      final db = memoryDb();
      addTearDown(db.close);
      await tester.runAsync(
        () => CustomMomentRepository(db).create(
          const CustomMomentDraft(
            name: 'Study wind-down',
            description: 'Put the laptop away.',
            minutes: 75,
          ),
        ),
      );
      await pumpScreen(tester, const MomentsScreen(), db: db);
      await _wait(tester);
      for (final name in ['Focus', 'Reading', 'Tag', 'Evening', 'Morning']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text('YOUR MOMENTS'), findsOneWidget);
      expect(find.text('Study wind-down'), findsOneWidget);
      expect(find.text('My moment'), findsOneWidget);
      expect(find.text('1 h 15 min'), findsOneWidget);
      expect(find.text('Create your own moment'), findsOneWidget);
      // Vaste momenten hebben geen verwijderknop.
      expect(find.text('Delete'), findsNothing);
    });

    screenTest('Create opent een leeg formulier', (tester) async {
      await pumpScreen(tester, const MomentsScreen());
      await _wait(tester);
      await _tapVisible(tester, find.text('Create your own moment'));
      expect(find.text('New moment'), findsOneWidget);
    });

    screenTest('detail toont de instellingen en start het moment',
        (tester) async {
      final db = memoryDb();
      addTearDown(db.close);
      final m = (await tester.runAsync(
        () => CustomMomentRepository(db).create(
          const CustomMomentDraft(
            name: 'Study wind-down',
            description: 'Put the laptop away.',
            icon: CustomMomentIcon.moon,
            minutes: 75,
            androidPackages: {'a.app', 'b.app'},
          ),
        ),
      ))!;
      CustomMoment? started;
      await pumpScreen(
        tester,
        CustomMomentDetailScreen(
          momentId: m.id,
          isIos: false,
          onStart: (m) => started = m,
        ),
        db: db,
      );
      await _wait(tester);
      expect(find.text('Study wind-down'), findsOneWidget);
      expect(find.text('Put the laptop away.'), findsOneWidget);
      expect(find.text('Your setup'), findsOneWidget);
      expect(find.text('1 h 15 min'), findsNWidgets(2));
      expect(find.text('2 apps'), findsOneWidget);
      expect(find.text('Moon'), findsOneWidget);
      await tester.tap(find.text('Start moment'));
      expect(started?.id, m.id);
    });

    screenTest('aanpassen begint met de bewaarde waarden', (tester) async {
      final db = memoryDb();
      addTearDown(db.close);
      final m = (await tester.runAsync(
        () => CustomMomentRepository(db).create(
          const CustomMomentDraft(name: 'Oud', minutes: 75),
        ),
      ))!;
      await pumpScreen(
        tester,
        CustomMomentDetailScreen(momentId: m.id, isIos: false, onStart: (_) {}),
        db: db,
      );
      await _wait(tester);
      await _tapVisible(tester, find.text('Edit'));
      expect(find.text('Edit moment'), findsOneWidget);
      expect(find.text('1 h 15 min'), findsOneWidget);
      await tester.enterText(_name, 'Nieuw');
      await tester.pump();
      await _tapVisible(tester, find.text('Save moment'));
      await _wait(tester);
      expect(find.text('Nieuw'), findsOneWidget);
      expect((await _moments(tester, db)).single.name, 'Nieuw');
    });

    screenTest('verwijderen vraagt eerst en laat sessies staan',
        (tester) async {
      final db = memoryDb();
      addTearDown(db.close);
      final m = (await tester.runAsync(
        () => CustomMomentRepository(db).create(
          const CustomMomentDraft(name: 'Study wind-down'),
        ),
      ))!;
      await tester.runAsync(
        () => FocusSessionRepository(db).recordFinished(
          mode: 'custom',
          source: SessionSource.manual,
          platform: SessionPlatform.android,
          startedAt: DateTime(2026, 12, 1, 20),
          endedAt: DateTime(2026, 12, 1, 20, 30),
          outcome: SessionOutcome.completed,
        ),
      );
      await pumpScreen(
        tester,
        _Host(
          CustomMomentDetailScreen(
            momentId: m.id,
            isIos: false,
            onStart: (_) {},
          ),
        ),
        db: db,
      );
      await tester.tap(find.text('open'));
      await _wait(tester);

      await _tapVisible(tester, find.text('Delete'));
      expect(find.text('Delete “Study wind-down”?'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(await _moments(tester, db), hasLength(1));

      await _tapVisible(tester, find.text('Delete'));
      await tester.tap(find.text('Delete moment'));
      await _wait(tester);
      expect(find.text('Your setup'), findsNothing);
      expect(await _moments(tester, db), isEmpty);
      final sessions =
          await tester.runAsync(() => db.select(db.focusSessions).get());
      expect(sessions, hasLength(1));
    });
  });

  screenTest('appkiezer: niet meer geïnstalleerde apps vallen weg',
      (tester) async {
    Set<String>? chosen;
    await pumpScreen(
      tester,
      _Host(
        MomentAppPickerScreen(
          kind: MomentKind.custom,
          selection: const {'a.app', 'gone.app'},
          onChosen: (apps) => chosen = apps,
          momentName: 'Study',
          loadApps: () async => const [
            PickableApp(name: 'A', id: 'a.app'),
            PickableApp(name: 'B', id: 'b.app'),
          ],
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await _wait(tester);
    expect(find.text('Apps for Study'), findsOneWidget);
    await tester.tap(find.text('Save · 1 selected'));
    await tester.pumpAndSettle();
    expect(chosen, {'a.app'});
  });
}
