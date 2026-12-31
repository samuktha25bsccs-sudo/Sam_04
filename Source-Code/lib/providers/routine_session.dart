import 'package:flutter/foundation.dart';

import '../models/routine_activity.dart';
import '../models/routine_period.dart';

class RoutineSession extends ChangeNotifier {
  final Map<_RoutineKey, List<RoutineActivity>> _activitiesByRoutine = {};
  final Map<_RoutineKey, Set<String>> _completedByRoutine = {};
  _RoutineKey _activeRoutineKey = (
    profileId: null,
    period: RoutinePeriod.morning,
  );

  List<RoutineActivity> get activities => _activitiesByRoutine.putIfAbsent(
    _activeRoutineKey,
    () => defaultRoutineActivitiesFor(_activeRoutineKey.period),
  );

  Set<String> get _completedIds =>
      _completedByRoutine.putIfAbsent(_activeRoutineKey, () => {});

  int get completedCount => _completedIds.length;
  int get totalCount => activities.length;
  int get stars => completedCount;
  List<RoutineActivity> get completedActivities => activities
      .where((activity) => _completedIds.contains(activity.id))
      .toList(growable: false);
  RoutineActivity? get nextActivity {
    for (final activity in activities) {
      if (!_completedIds.contains(activity.id)) {
        return activity;
      }
    }
    return null;
  }

  bool isCompleted(String activityId) => _completedIds.contains(activityId);

  void selectProfile(String? profileId) =>
      selectRoutine(profileId, RoutinePeriod.morning);

  void selectRoutine(String? profileId, RoutinePeriod period) {
    final nextRoutineKey = (profileId: profileId, period: period);
    if (_activeRoutineKey == nextRoutineKey) {
      return;
    }

    _activeRoutineKey = nextRoutineKey;
    _completedByRoutine.putIfAbsent(_activeRoutineKey, () => {});
    _activitiesByRoutine.putIfAbsent(
      _activeRoutineKey,
      () => defaultRoutineActivitiesFor(period),
    );
    notifyListeners();
  }

  void setActiveActivities(List<RoutineActivity> activities) {
    if (activities.isEmpty) {
      throw ArgumentError.value(activities, 'activities', 'Must not be empty.');
    }
    final activityIds = activities.map((activity) => activity.id).toSet();
    if (activityIds.length != activities.length) {
      throw ArgumentError.value(
        activities,
        'activities',
        'Activity identifiers must be unique.',
      );
    }

    _activitiesByRoutine[_activeRoutineKey] = List.unmodifiable(activities);
    _completedIds.removeWhere((id) => !activityIds.contains(id));
    notifyListeners();
  }

  void toggleActivity(String activityId) {
    if (!activities.any((activity) => activity.id == activityId)) {
      return;
    }

    if (!_completedIds.add(activityId)) {
      _completedIds.remove(activityId);
    }
    notifyListeners();
  }
}

typedef _RoutineKey = ({String? profileId, RoutinePeriod period});
