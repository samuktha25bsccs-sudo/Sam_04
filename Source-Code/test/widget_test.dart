import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:autiroutine/app.dart';
import 'package:autiroutine/models/routine_activity.dart';
import 'package:autiroutine/models/routine_period.dart';
import 'package:autiroutine/providers/routine_session.dart';
import 'package:autiroutine/screens/countdown_timer_dialog.dart';
import 'package:autiroutine/screens/routine_screen.dart';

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

  testWidgets('Picture instructions complete an activity step by step', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    final session = RoutineSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: AnimatedBuilder(
          animation: session,
          builder: (context, _) =>
              RoutineScreen(session: session, onPeriodChanged: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('activity-picture-brush-teeth')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('Put toothpaste on your toothbrush.'), findsOneWidget);

    await tester.ensureVisible(find.text('Start activity timer'));
    await tester.tap(find.text('Start activity timer'));
    await tester.pumpAndSettle();
    expect(find.text('03:00'), findsOneWidget);
    await tester.tap(find.text('Close').last);
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);

    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    expect(find.text('Step 3 of 3'), findsOneWidget);
    await tester.tap(find.text('Mark activity done'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 5 steps'), findsOneWidget);
    expect(session.isCompleted('brush-teeth'), isTrue);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('Countdown timer can pause, reset, and finish', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        home: CountdownTimerDialog(
          activity: const RoutineActivity(
            id: 'one-minute',
            title: 'One-minute activity',
            picture: '⏱️',
            durationMinutes: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('01:00'), findsOneWidget);

    await tester.tap(find.text('Start timer'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('00:55'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('00:55'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('01:00'), findsOneWidget);

    final soundSwitch = find.byType(Switch).first;
    await tester.tap(soundSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(soundSwitch).value, isTrue);
    await tester.tap(soundSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(soundSwitch).value, isFalse);

    await tester.tap(find.text('Start timer'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 60));
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Time is up'), findsOneWidget);
    expect(find.text('Start again'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('Daily routine shows picture cards for core activities', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    final session = RoutineSession();
    addTearDown(session.dispose);
    var selectedPeriod = RoutinePeriod.morning;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => RoutineScreen(
            session: session,
            selectedPeriod: selectedPeriod,
            onPeriodChanged: (period) {
              setState(() => selectedPeriod = period);
              session.selectRoutine(null, period);
              session.setActiveActivities(defaultRoutineActivitiesFor(period));
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily routine'), findsOneWidget);
    expect(find.text('0 of 5 steps'), findsOneWidget);
    final routineScroll = find.byType(Scrollable).first;
    const activities = <({String id, String title, RoutinePeriod period})>[
      (
        id: 'brush-teeth',
        title: 'Brush your teeth',
        period: RoutinePeriod.morning,
      ),
      (id: 'take-bath', title: 'Take a bath', period: RoutinePeriod.morning),
      (id: 'get-dressed', title: 'Get dressed', period: RoutinePeriod.morning),
      (id: 'eat-lunch', title: 'Eat lunch', period: RoutinePeriod.afternoon),
      (id: 'study-time', title: 'Study time', period: RoutinePeriod.afternoon),
      (id: 'eat-dinner', title: 'Eat dinner', period: RoutinePeriod.evening),
      (id: 'bedtime', title: 'Get ready for bed', period: RoutinePeriod.night),
    ];

    for (final activity in activities) {
      if (activity.period != selectedPeriod) {
        await tester.drag(routineScroll, const Offset(0, 1000));
        await tester.pumpAndSettle();
        final periodChip = find.byKey(
          ValueKey('routine-period-${activity.period.name}'),
        );
        await tester.scrollUntilVisible(
          periodChip,
          280,
          scrollable: routineScroll,
        );
        await tester.tap(periodChip);
        await tester.pumpAndSettle();
      }
      final picture = find.byKey(ValueKey('activity-picture-${activity.id}'));
      await tester.scrollUntilVisible(picture, 280, scrollable: routineScroll);
      expect(picture, findsOneWidget);
      expect(find.text(activity.title), findsOneWidget);
    }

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
      find.text('Morning routine for Milo'),
      300,
      scrollable: teacherScroll,
    );
    expect(find.text('Morning routine for Milo'), findsOneWidget);

    final afternoonChip = find.byKey(
      const ValueKey('builder-period-afternoon'),
    );
    await tester.scrollUntilVisible(
      afternoonChip,
      300,
      scrollable: teacherScroll,
    );
    await tester.tap(afternoonChip);
    await tester.pumpAndSettle();
    expect(find.text('Afternoon routine for Milo'), findsOneWidget);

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
    await tester.enterText(
      find.byKey(const ValueKey('teacher-step-instruction-0')),
      'Read one page.',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Read a book'),
      300,
      scrollable: teacherScroll,
    );
    expect(find.text('Read a book'), findsOneWidget);
    expect(find.text('12 minutes'), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('Parents can build separate routines for each part of the day', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore the routine'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add child'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Milo');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    final dashboardScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('open-routine-builder')),
      300,
      scrollable: dashboardScroll,
    );
    await tester.tap(find.byKey(const ValueKey('open-routine-builder')));
    await tester.pumpAndSettle();
    expect(find.text('Routine builder'), findsOneWidget);

    final builderScroll = find.byType(Scrollable).first;
    final afternoonChip = find.byKey(
      const ValueKey('builder-period-afternoon'),
    );
    await tester.scrollUntilVisible(
      afternoonChip,
      300,
      scrollable: builderScroll,
    );
    await tester.tap(afternoonChip);
    await tester.pumpAndSettle();
    expect(find.text('Afternoon routine for Milo'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('teacher-add-activity')),
      300,
      scrollable: builderScroll,
    );
    await tester.tap(find.byKey(const ValueKey('teacher-add-activity')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('teacher-activity-title')),
      'After-school reading',
    );
    await tester.enterText(
      find.byKey(const ValueKey('teacher-activity-duration')),
      '18',
    );
    await tester.enterText(
      find.byKey(const ValueKey('teacher-step-instruction-0')),
      'Open the book to your page.',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('teacher-add-step')));
    await tester.tap(find.byKey(const ValueKey('teacher-add-step')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('teacher-step-instruction-1')),
      'Read one page.',
    );
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('After-school reading'),
      300,
      scrollable: builderScroll,
    );
    expect(find.text('After-school reading'), findsOneWidget);

    await tester.drag(builderScroll, const Offset(0, 1500));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('builder-period-evening')),
      300,
      scrollable: builderScroll,
    );
    await tester.tap(find.byKey(const ValueKey('builder-period-evening')));
    await tester.pumpAndSettle();
    expect(find.text('Evening routine for Milo'), findsOneWidget);
    await tester.drag(builderScroll, const Offset(0, 1500));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('builder-period-afternoon')),
      300,
      scrollable: builderScroll,
    );
    await tester.tap(afternoonChip);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('After-school reading'),
      300,
      scrollable: builderScroll,
    );
    expect(find.text('After-school reading'), findsOneWidget);

    await tester.drag(builderScroll, const Offset(0, 1500));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Done'),
      300,
      scrollable: builderScroll,
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Afternoon'), findsOneWidget);
    final routineScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('After-school reading'),
      300,
      scrollable: routineScroll,
    );
    expect(find.text('After-school reading'), findsOneWidget);
    await tester.tap(find.text('After-school reading'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 2'), findsOneWidget);
    expect(find.text('Open the book to your page.'), findsOneWidget);
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    expect(find.text('Read one page.'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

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

  testWidgets('Parents can set a daily activity reminder', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const AutiRoutineApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore the routine'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add child'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Milo');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('open-activity-reminders')),
    );
    await tester.tap(find.byKey(const ValueKey('open-activity-reminders')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-activity-reminder')));
    await tester.pumpAndSettle();
    expect(find.text('Set a daily reminder'), findsOneWidget);

    await tester.tap(find.text('Save reminder'));
    await tester.pumpAndSettle();
    expect(find.text('Brush your teeth'), findsOneWidget);
    expect(find.textContaining('8:00 AM'), findsOneWidget);
    expect(find.byKey(const ValueKey('reminder-enabled-1')), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
