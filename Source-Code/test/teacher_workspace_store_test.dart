import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:autiroutine/models/routine_activity.dart';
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

    final restored = TeacherWorkspaceStore();
    await restored.load();

    expect(restored.isAssigned('milo'), isTrue);
    expect(
      restored.activitiesFor('milo').map((activity) => activity.title),
      contains('Read a book'),
    );
    expect(
      restored.activitiesFor('other').length,
      defaultRoutineActivities.length,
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
