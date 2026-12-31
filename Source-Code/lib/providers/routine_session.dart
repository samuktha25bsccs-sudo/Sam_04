import 'package:flutter/foundation.dart';

import '../models/routine_activity.dart';

class RoutineSession extends ChangeNotifier {
  final Map<String, List<RoutineActivity>> _activitiesByProfile = {};
  static const _unassignedProfileId = '__unassigned__';
  final Map<String, Set<String>> _completedByProfile = {};
  String _activeProfileKey = _unassignedProfileId;

  List<RoutineActivity> get activities => _activitiesByProfile.putIfAbsent(
    _activeProfileKey,
    () => defaultRoutineActivities,
  );

  Set<String> get _completedIds =>
      _completedByProfile.putIfAbsent(_activeProfileKey, () => {});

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

  void selectProfile(String? profileId) {
    final nextProfileKey = profileId ?? _unassignedProfileId;
    if (_activeProfileKey == nextProfileKey) {
      return;
    }

    _activeProfileKey = nextProfileKey;
    _completedByProfile.putIfAbsent(_activeProfileKey, () => {});
    _activitiesByProfile.putIfAbsent(
      _activeProfileKey,
      () => defaultRoutineActivities,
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

    _activitiesByProfile[_activeProfileKey] = List.unmodifiable(activities);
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
