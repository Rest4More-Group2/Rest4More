import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

/// De rol van de duurkiezer met dit label ("Hours" of "Minutes").
Finder durationWheel(String label) => find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == label,
      ),
      matching: find.byType(CupertinoPicker),
    );

/// Draait de rol [steps] stappen verder (negatief is terug).
Future<void> scrollWheel(WidgetTester tester, String label, int steps) async {
  await tester.drag(durationWheel(label), Offset(0, -44.0 * steps));
  await tester.pumpAndSettle();
}
