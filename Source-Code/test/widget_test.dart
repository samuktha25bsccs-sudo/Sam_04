import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:autiroutine/app.dart';

void main() {
  testWidgets('Landing page introduces the routine and opens the app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());

    expect(
      find.text('A little more clarity,\none step at a time.'),
      findsOneWidget,
    );
    expect(find.text('Picture-led steps'), findsOneWidget);
    expect(find.text('Ways to communicate'), findsOneWidget);
    expect(find.text('For children'), findsOneWidget);
    expect(find.text('For parents & caregivers'), findsOneWidget);
    expect(find.text('For teachers'), findsOneWidget);
    expect(find.text('How AutiRoutine works'), findsOneWidget);
    expect(find.text('Complete a step'), findsOneWidget);

    await tester.tap(find.text('Explore the routine'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('AutiRoutine shows child-friendly mobile navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());
    await tester.tap(find.text('Explore the routine'));
    await tester.pumpAndSettle();
    expect(find.text('AutiRoutine'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);

    await tester.tap(find.text('Schedule'));
    await tester.pump();
    expect(find.text('Schedule'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('AutiRoutine switches to a side rail on wide screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());
    await tester.tap(find.text('Explore the routine'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('Completing a routine step updates progress and rewards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());
    await tester.tap(find.text('Explore the routine'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 5 steps'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('activity-brush-teeth')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 5 steps'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('1 stars today'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
