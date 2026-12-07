import 'package:flutter_test/flutter_test.dart';
import 'package:rest4more/data/moments/fixed_window.dart';
import 'package:rest4more/data/moments/fixed_window_service.dart';
import 'package:rest4more/providers/repository_providers.dart';
import 'package:rest4more/screens/window_run_screen.dart';

import 'onboarding_test_support.dart';

/// Een toestel zonder echte blokkade: houdt alleen de stand bij.
class _FakeWindow implements FixedWindowService {
  _FakeWindow(this.status_);

  WindowStatus status_;
  final paused = <int>[];
  var resumed = 0;

  @override
  Future<WindowStatus> status() async => status_;

  @override
  Future<void> pause(int minutes) async {
    paused.add(minutes);
    final now = DateTime.now();
    status_ = WindowStatus(
      active: status_.active,
      pausedUntil: now.add(Duration(minutes: minutes)),
      pauses: [...status_.pauses, now],
    );
  }

  @override
  Future<void> resume() async {
    resumed++;
    status_ = WindowStatus(active: status_.active, pauses: status_.pauses);
  }

  var stopped = 0;

  @override
  Future<void> stopForNow() async => stopped++;

  @override
  Future<bool> takeBreakRequest() async => false;

  @override
  Future<void> apply(FixedWindowPlan plan) async {}
}

WindowOccurrence _running() {
  final now = DateTime.now();
  return WindowOccurrence(
    weekday: now.weekday,
    start: now.subtract(const Duration(hours: 1)),
    end: now.add(const Duration(hours: 2, minutes: 30)),
  );
}

Future<void> _open(WidgetTester tester, _FakeWindow fake) async {
  await pumpScreen(
    tester,
    const WindowRunScreen(),
    overrides: [fixedWindowServiceProvider.overrideWithValue(fake)],
  );
  // Het plan komt uit de database; die heeft echte tijd nodig.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  screenTest('een lopend venster toont de tijd die over is en een pauzeknop',
      (tester) async {
    await _open(tester, _FakeWindow(WindowStatus(active: _running())));
    expect(find.text('Fixed time window'), findsOneWidget);
    expect(find.textContaining('2:29:'), findsOneWidget);
    expect(find.text('Take a break'), findsOneWidget);
    expect(find.text('End early'), findsOneWidget);
  });

  screenTest('een pauze: eerst ademen, dan hoe lang, dan bevestigen',
      (tester) async {
    final fake = _FakeWindow(WindowStatus(active: _running()));
    await _open(tester, fake);
    await tester.tap(find.text('Take a break'));
    await tester.pumpAndSettle();
    // Dezelfde adempauze als bij het tijdelijk vrijgeven van een app.
    expect(find.text('Take a moment to breathe'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('How long a break do you need?'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    await tester.tap(find.text('Start break'));
    await tester.pumpAndSettle();
    expect(fake.paused, [15]);
    expect(find.text('On a break'), findsOneWidget);
    expect(find.text('APPS AVAILABLE'), findsOneWidget);
    expect(find.text('1 break today'), findsOneWidget);

    await tester.tap(find.text('Block apps again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(fake.resumed, 1);
    expect(find.text('Take a break'), findsOneWidget);
  });

  screenTest('eerder stoppen gaat via dezelfde adempauze als een sessie',
      (tester) async {
    final fake = _FakeWindow(WindowStatus(active: _running()));
    await _open(tester, fake);
    await tester.tap(find.text('End early'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Take a moment to breathe'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Would you like to stop this window early, or keep going?'),
        findsOneWidget);
    await tester.tap(find.text('Stop window'));
    await tester.pumpAndSettle();
    expect(fake.stopped, 1);
  });

  screenTest('na het venster staat er dat het klaar is', (tester) async {
    await _open(tester, _FakeWindow(const WindowStatus()));
    expect(find.text('Well done'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });
}
