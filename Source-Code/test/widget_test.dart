import 'package:flutter_test/flutter_test.dart';

import 'package:autiroutine/app.dart';

void main() {
  testWidgets('AutiRoutine shell renders navigation', (tester) async {
    await tester.pumpWidget(const AutiRoutineApp());
    expect(find.text('AutiRoutine'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
