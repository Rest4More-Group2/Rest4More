import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rest4more/screens/duration_sheet.dart';

import 'duration_test_support.dart';
import 'onboarding_test_support.dart';

/// Een knop die de duurkiezer opent en de uitkomst bewaart.
class _Host extends StatelessWidget {
  const _Host({required this.initial, required this.onResult});

  final int initial;
  final ValueChanged<int?> onResult;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async =>
                onResult(await showDurationSheet(context, initialMinutes: initial)),
            child: const Text('open'),
          ),
        ),
      );
}

List<String> _wheelTexts(String label) => [
      for (final e in find
          .descendant(of: durationWheel(label), matching: find.byType(Text))
          .evaluate())
        (e.widget as Text).data!,
    ];

void main() {
  screenTest('op 2 uur staan de minuten vast op 00', (tester) async {
    int? result = -1;
    await pumpScreen(tester, _Host(initial: 75, onResult: (r) => result = r));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Set 1 h 15 min'), findsOneWidget);
    expect(
      find.textContaining('from 1 min to 2 h. At 2 h, minutes lock to 00'),
      findsOneWidget,
    );

    await scrollWheel(tester, 'Hours', 1);
    expect(_wheelTexts('Minutes'), ['00']);
    expect(find.text('Set 2 h'), findsOneWidget);
    // Verder dan 2 uur bestaat niet.
    await scrollWheel(tester, 'Hours', 1);
    expect(find.text('Set 2 h'), findsOneWidget);

    await tester.tap(find.text('Set 2 h'));
    await tester.pumpAndSettle();
    expect(result, 120);
  });

  screenTest('op 0 uur begint de minutenrol bij 1 minuut', (tester) async {
    int? result = -1;
    await pumpScreen(tester, _Host(initial: 5, onResult: (r) => result = r));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await scrollWheel(tester, 'Minutes', -10);
    expect(find.text('Set 1 min'), findsOneWidget);
    await tester.tap(find.text('Set 1 min'));
    await tester.pumpAndSettle();
    expect(result, 1);
  });

  screenTest('annuleren houdt de oude waarde', (tester) async {
    int? result = -1;
    await pumpScreen(tester, _Host(initial: 30, onResult: (r) => result = r));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await scrollWheel(tester, 'Minutes', 5);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.byType(CupertinoPicker), findsNothing);
  });
}
