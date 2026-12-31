import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:autiroutine/models/routine_activity.dart';
import 'package:autiroutine/models/routine_period.dart';
import 'package:autiroutine/models/routine_step.dart';
import 'package:autiroutine/providers/teacher_workspace_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('assignments and edited routines persist on this device', () async {
    final workspace = TeacherWorkspaceStore();
    await workspace.load();
    await workspace.setAssigned('milo', true);
    final activities = [
      ...defaultRoutineActivities,
      const RoutineActivity(
        id: 'read-book',
        title: 'Read a book',
        picture: '📚',
        durationMinutes: 10,
      ),
    ];
    await workspace.saveRoutine('milo', activities);
    await workspace.saveRoutine(
      'milo',
      nightRoutineActivities,
      period: RoutinePeriod.night,
    );

    final restored = TeacherWorkspaceStore();
    await restored.load();

    expect(restored.isAssigned('milo'), isTrue);
    expect(
      restored.activitiesFor('milo').map((activity) => activity.title),
      contains('Read a book'),
    );
    expect(
      restored.activitiesFor('milo', period: RoutinePeriod.night).length,
      nightRoutineActivities.length,
    );
    expect(
      restored
          .activitiesFor('milo', period: RoutinePeriod.afternoon)
          .map((activity) => activity.id),
      afternoonRoutineActivities.map((activity) => activity.id),
    );
    expect(
      restored.activitiesFor('other').length,
      defaultRoutineActivities.length,
    );
  });

  test('loads legacy single-routine data as a morning routine', () async {
    SharedPreferences.setMockInitialValues({
      'autiroutine.teacher_workspace.v1': jsonEncode({
        'assignedProfileIds': ['milo'],
        'routineOverrides': {
          'milo': defaultRoutineActivities
              .map((activity) => activity.toJson())
              .toList(),
        },
      }),
    });

    final workspace = TeacherWorkspaceStore();
    await workspace.load();

    expect(
      workspace.activitiesFor('milo').map((activity) => activity.id),
      defaultRoutineActivities.map((activity) => activity.id),
    );
    expect(
      workspace
          .activitiesFor('milo', period: RoutinePeriod.night)
          .map((activity) => activity.id),
      nightRoutineActivities.map((activity) => activity.id),
    );
  });

  test('parents can save a routine without a teacher assignment', () async {
    final workspace = TeacherWorkspaceStore();
    await workspace.load();

    await workspace.saveRoutineForProfile(
      'milo',
      afternoonRoutineActivities,
      period: RoutinePeriod.afternoon,
    );

    expect(workspace.isAssigned('milo'), isFalse);
    expect(
      workspace
          .activitiesFor('milo', period: RoutinePeriod.afternoon)
          .map((activity) => activity.id),
      afternoonRoutineActivities.map((activity) => activity.id),
    );
  });

  test('activity instructions serialize and legacy activities still load', () {
    final activity = afternoonRoutineActivities.first;
    final restored = RoutineActivity.fromJson(activity.toJson());

    expect(
      restored.steps.map((step) => step.instruction),
      activity.steps.map((step) => step.instruction),
    );
    final legacy = RoutineActivity.fromJson({
      'id': 'legacy',
      'title': 'Legacy activity',
      'picture': '📚',
      'durationMinutes': 10,
    });
    expect(legacy.steps, isEmpty);
  });

  test('rejects invalid step instructions before saving a routine', () async {
    final workspace = TeacherWorkspaceStore();
    await workspace.load();
    final invalidActivity = RoutineActivity(
      id: 'invalid',
      title: 'Invalid activity',
      picture: '📚',
      durationMinutes: 10,
      steps: const [
        RoutineStep(id: 'repeat', instruction: 'Open the book.', picture: '📖'),
        RoutineStep(id: 'repeat', instruction: 'Turn the page.', picture: '📖'),
      ],
    );

    await expectLater(
      workspace.saveRoutineForProfile('milo', [
        ...defaultRoutineActivities,
        invalidActivity,
      ]),
      throwsArgumentError,
    );
    expect(
      workspace.activitiesFor('milo').map((activity) => activity.id),
      defaultRoutineActivities.map((activity) => activity.id),
    );
  });

  test('does not allow editing an unassigned child routine', () async {
    final workspace = TeacherWorkspaceStore();
    await workspace.load();

    await expectLater(
      workspace.saveRoutine('milo', defaultRoutineActivities),
      throwsArgumentError,
    );
  });
}
