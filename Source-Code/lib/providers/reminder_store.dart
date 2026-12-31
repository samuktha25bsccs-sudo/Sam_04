import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../models/activity_reminder.dart';

abstract interface class ActivityReminderScheduler {
  bool get supportsDeviceNotifications;
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> scheduleDaily(ActivityReminder reminder);
  Future<void> cancel(int id);
}

class LocalActivityReminderScheduler implements ActivityReminderScheduler {
  LocalActivityReminderScheduler({
    FlutterLocalNotificationsPlugin? notifications,
  }) : _notifications = notifications ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _notifications;
  bool _isInitialized = false;

  @override
  bool get supportsDeviceNotifications =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> initialize() async {
    if (!supportsDeviceNotifications || _isInitialized) {
      return;
    }

    timezone_data.initializeTimeZones();
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    timezone.setLocalLocation(timezone.getLocation(localTimezone.identifier));
    final initialized = await _notifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    if (initialized != true) {
      throw const ReminderStoreException(
        'Device reminders could not be initialized.',
      );
    }
    _isInitialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (!supportsDeviceNotifications) {
      return false;
    }
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final enabled = await android?.areNotificationsEnabled();
    if (enabled == true) {
      return true;
    }
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> scheduleDaily(ActivityReminder reminder) async {
    if (!supportsDeviceNotifications) {
      return;
    }
    final now = timezone.TZDateTime.now(timezone.local);
    var scheduled = timezone.TZDateTime(
      timezone.local,
      now.year,
      now.month,
      now.day,
      reminder.hour,
      reminder.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      reminder.id,
      'AutiRoutine reminder',
      '${reminder.activityTitle} is coming up for ${reminder.profileName}.',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'autiroutine_activity_reminders',
          'Routine reminders',
          channelDescription: 'Daily reminders for planned routine activities.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (supportsDeviceNotifications && _isInitialized) {
      await _notifications.cancel(id);
    }
  }
}

class ReminderStore extends ChangeNotifier {
  ReminderStore({ActivityReminderScheduler? scheduler})
    : _scheduler = scheduler ?? LocalActivityReminderScheduler();

  static const _storageKey = 'autiroutine.activity_reminders.v1';

  final ActivityReminderScheduler _scheduler;
  List<ActivityReminder> _reminders = const [];
  final Map<int, DateTime> _lastInAppNotificationDate = {};
  bool _isLoaded = false;

  List<ActivityReminder> get reminders => List.unmodifiable(_reminders);
  bool get isLoaded => _isLoaded;
  bool get supportsDeviceNotifications =>
      _scheduler.supportsDeviceNotifications;

  Future<void> load() async {
    final SharedPreferences preferences;
    try {
      preferences = await SharedPreferences.getInstance();
    } on PlatformException catch (error) {
      throw ReminderStoreException(
        error.message ?? 'Activity reminders could not be loaded.',
      );
    } on MissingPluginException {
      throw const ReminderStoreException(
        'Activity reminder storage is unavailable on this platform.',
      );
    }
    final saved = preferences.getString(_storageKey);
    if (saved != null) {
      final decoded = jsonDecode(saved);
      if (decoded is! List) {
        throw const FormatException('Saved activity reminders are invalid.');
      }
      _reminders = List.unmodifiable(decoded.map(ActivityReminder.fromJson));
      if (_reminders.map((reminder) => reminder.id).toSet().length !=
          _reminders.length) {
        throw const FormatException(
          'Saved activity reminder identifiers are not unique.',
        );
      }
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addReminder(ActivityReminder reminder) async {
    _ensureLoaded();
    _validate(reminder);
    final id = _reminders.isEmpty
        ? 1
        : _reminders.map((item) => item.id).reduce((a, b) => a > b ? a : b) + 1;
    final created = ActivityReminder(
      id: id,
      profileId: reminder.profileId,
      profileName: reminder.profileName,
      period: reminder.period,
      activityId: reminder.activityId,
      activityTitle: reminder.activityTitle,
      activityPicture: reminder.activityPicture,
      hour: reminder.hour,
      minute: reminder.minute,
      enabled: reminder.enabled,
    );
    await _replace([..._reminders, created], scheduled: created);
  }

  Future<void> setEnabled(int id, bool enabled) async {
    _ensureLoaded();
    final index = _reminders.indexWhere((reminder) => reminder.id == id);
    if (index == -1) {
      throw ArgumentError.value(id, 'id', 'Reminder not found.');
    }
    final previous = _reminders[index];
    if (previous.enabled == enabled) {
      return;
    }
    final updated = previous.copyWith(enabled: enabled);
    final next = [..._reminders]..[index] = updated;
    await _replace(
      next,
      scheduled: enabled ? updated : null,
      cancelledId: enabled ? null : id,
      previous: previous,
    );
  }

  Future<void> deleteReminder(int id) async {
    _ensureLoaded();
    final previous = _reminders
        .where((reminder) => reminder.id == id)
        .firstOrNull;
    if (previous == null) {
      return;
    }
    final next = _reminders.where((reminder) => reminder.id != id).toList();
    await _replace(next, cancelledId: id, previous: previous);
  }

  List<ActivityReminder> dueInAppReminders(DateTime now) {
    if (!_isLoaded || supportsDeviceNotifications) {
      return const [];
    }
    final due = <ActivityReminder>[];
    for (final reminder in _reminders) {
      if (!reminder.enabled ||
          reminder.hour != now.hour ||
          reminder.minute != now.minute) {
        continue;
      }
      final lastDate = _lastInAppNotificationDate[reminder.id];
      if (lastDate != null &&
          lastDate.year == now.year &&
          lastDate.month == now.month &&
          lastDate.day == now.day) {
        continue;
      }
      _lastInAppNotificationDate[reminder.id] = DateTime(
        now.year,
        now.month,
        now.day,
      );
      due.add(reminder);
    }
    return List.unmodifiable(due);
  }

  Future<void> _replace(
    List<ActivityReminder> next, {
    ActivityReminder? scheduled,
    int? cancelledId,
    ActivityReminder? previous,
  }) async {
    if (scheduled != null && _scheduler.supportsDeviceNotifications) {
      await _scheduler.initialize();
      if (!await _scheduler.requestPermission()) {
        throw const ReminderStoreException(
          'Allow notifications in Android settings to enable this reminder.',
        );
      }
      await _scheduler.scheduleDaily(scheduled);
    } else if (cancelledId != null) {
      await _scheduler.cancel(cancelledId);
    }

    try {
      await _save(next);
    } catch (_) {
      if (previous?.enabled == true && _scheduler.supportsDeviceNotifications) {
        await _scheduler.scheduleDaily(previous!);
      } else if (scheduled != null) {
        await _scheduler.cancel(scheduled.id);
      }
      rethrow;
    }
    _reminders = List.unmodifiable(next);
    notifyListeners();
  }

  Future<void> _save(List<ActivityReminder> reminders) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        _storageKey,
        jsonEncode(reminders.map((reminder) => reminder.toJson()).toList()),
      );
      if (!saved) {
        throw const ReminderStoreException(
          'Activity reminders could not be saved on this device.',
        );
      }
    } on PlatformException catch (error) {
      throw ReminderStoreException(
        error.message ?? 'Activity reminders could not be saved.',
      );
    } on MissingPluginException {
      throw const ReminderStoreException(
        'Activity reminder storage is unavailable on this platform.',
      );
    }
  }

  void _validate(ActivityReminder reminder) {
    if (reminder.profileId.isEmpty ||
        reminder.profileName.trim().isEmpty ||
        reminder.activityId.isEmpty ||
        reminder.activityTitle.trim().isEmpty ||
        reminder.activityPicture.isEmpty ||
        reminder.hour < 0 ||
        reminder.hour > 23 ||
        reminder.minute < 0 ||
        reminder.minute > 59) {
      throw ArgumentError.value(reminder, 'reminder', 'Reminder is invalid.');
    }
  }

  void _ensureLoaded() {
    if (!_isLoaded) {
      throw StateError('Activity reminders have not finished loading.');
    }
  }
}

class ReminderStoreException implements Exception {
  const ReminderStoreException(this.message);

  final String message;
}
