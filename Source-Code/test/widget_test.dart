import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:autiroutine/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Landing page introduces the routine and opens the app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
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
    await tester.pumpAndSettle();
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

  testWidgets('Parent and child dashboards share the selected profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore the routine'));
    await tester.pumpAndSettle();
    expect(find.text('No child profiles yet'), findsOneWidget);

    await tester.tap(find.text('Add child'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Milo');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    expect(find.text('Milo'), findsNWidgets(2));
    final dashboardScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('0 of 5 activities done'),
      300,
      scrollable: dashboardScroll,
    );
    expect(find.text('0 of 5 activities done'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('0 stars today'),
      300,
      scrollable: dashboardScroll,
    );
    expect(find.text('0 stars today'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('No activity updates yet'),
      300,
      scrollable: dashboardScroll,
    );
    expect(find.text('No activity updates yet'), findsOneWidget);

    await tester.drag(dashboardScroll, const Offset(0, 1600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Child dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Milo!'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('child-open-routine'))).height,
      greaterThanOrEqualTo(72),
    );
    expect(
      tester
          .widget<NavigationBar>(find.byType(NavigationBar))
          .destinations
          .length,
      3,
    );

    await tester.tap(find.text('Grown-ups'));
    await tester.pumpAndSettle();
    expect(find.text('Parent dashboard'), findsOneWidget);

    await tester.tap(find.text('Child dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('child-open-routine')));
    await tester.pumpAndSettle();
    expect(find.text("Today's schedule"), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grown-ups'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teacher dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('This device only'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    final teacherScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Routine for Milo'),
      300,
      scrollable: teacherScroll,
    );
    expect(find.text('Routine for Milo'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('teacher-add-activity')),
      300,
      scrollable: teacherScroll,
    );
    await tester.tap(find.byKey(const ValueKey('teacher-add-activity')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('teacher-activity-title')),
      'Read a book',
    );
    await tester.enterText(
      find.byKey(const ValueKey('teacher-activity-duration')),
      '12',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(find.text('Read a book'), findsOneWidget);
    expect(find.text('12 minutes'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('Parents can switch between and edit multiple child profiles', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore the routine'));
    await tester.pumpAndSettle();

    Future<void> addChild(String nickname) async {
      await tester.tap(find.text('Add child'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), nickname);
      await tester.tap(find.text('Save profile'));
      await tester.pumpAndSettle();
    }

    await addChild('Milo');
    await addChild('Ari');
    expect(find.text('Milo'), findsOneWidget);
    expect(find.text('Ari'), findsNWidgets(2));

    await tester.tap(find.text('Milo'));
    await tester.pumpAndSettle();
    final dashboardScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('edit-child-profile')),
      300,
      scrollable: dashboardScroll,
    );
    await tester.tap(find.byKey(const ValueKey('edit-child-profile')));
    await tester.pumpAndSettle();

    expect(find.text('Edit child profile'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Milo Bear');
    await tester.tap(find.widgetWithText(ChoiceChip, '🐢'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    await tester.drag(dashboardScroll, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('Milo Bear'), findsNWidgets(2));
    expect(find.text('Ari'), findsOneWidget);
    expect(find.text('🐢'), findsNWidgets(2));

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
