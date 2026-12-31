import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:autiroutine/models/activity_reminder.dart';
import 'package:autiroutine/models/routine_period.dart';
import 'package:autiroutine/providers/reminder_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('reminders persist and can be enabled or deleted', () async {
    final scheduler = _FakeReminderScheduler();
    final store = ReminderStore(scheduler: scheduler);
    await store.load();
    await store.addReminder(_reminder());

    expect(store.reminders, hasLength(1));
    expect(store.reminders.single.id, 1);
    expect(
      store.dueInAppReminders(DateTime(2026, 1, 1, 8)),
      hasLength(1),
    );
    expect(store.dueInAppReminders(DateTime(2026, 1, 1, 8)), isEmpty);

    final reloaded = ReminderStore(scheduler: scheduler);
    await reloaded.load();
    expect(reloaded.reminders.single.activityTitle, 'Brush your teeth');

    await store.setEnabled(1, false);
    expect(store.reminders.single.enabled, isFalse);
    await store.setEnabled(1, true);
    await store.deleteReminder(1);
    expect(store.reminders, isEmpty);

    final afterDelete = ReminderStore(scheduler: scheduler);
    await afterDelete.load();
    expect(afterDelete.reminders, isEmpty);
    store.dispose();
    reloaded.dispose();
    afterDelete.dispose();
  });

  test('an enabled Android reminder requests permission before saving', () async {
    final scheduler = _FakeReminderScheduler(
      supportsDeviceNotifications: true,
      permissionGranted: false,
    );
    final store = ReminderStore(scheduler: scheduler);
    await store.load();

    await expectLater(
      store.addReminder(_reminder()),
      throwsA(isA<ReminderStoreException>()),
    );
    expect(store.reminders, isEmpty);
    expect(scheduler.initializeCalls, 1);
    expect(scheduler.scheduleCalls, 0);
    store.dispose();
  });
}

ActivityReminder _reminder() => const ActivityReminder(
  id: 0,
  profileId: 'child-1',
  profileName: 'Alex',
  period: RoutinePeriod.morning,
  activityId: 'brush-teeth',
  activityTitle: 'Brush your teeth',
  activityPicture: '🪥',
  hour: 8,
  minute: 0,
);

class _FakeReminderScheduler implements ActivityReminderScheduler {
  _FakeReminderScheduler({
    this.supportsDeviceNotifications = false,
    this.permissionGranted = true,
  });

  @override
  final bool supportsDeviceNotifications;
  final bool permissionGranted;
  int initializeCalls = 0;
  int scheduleCalls = 0;
  final Set<int> cancelledIds = {};

  @override
  Future<void> initialize() async {
    initializeCalls++;
  }

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleDaily(ActivityReminder reminder) async {
    scheduleCalls++;
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }
}
