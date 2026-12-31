import 'package:flutter/foundation.dart';

import '../models/routine_activity.dart';

class RoutineSession extends ChangeNotifier {
  RoutineSession()
    : activities = const [
        RoutineActivity(
          id: 'wash-face',
          title: 'Wash your face',
          picture: '🧼',
          durationMinutes: 5,
        ),
        RoutineActivity(
          id: 'get-dressed',
          title: 'Get dressed',
          picture: '👕',
          durationMinutes: 10,
        ),
        RoutineActivity(
          id: 'brush-teeth',
          title: 'Brush your teeth',
          picture: '🪥',
          durationMinutes: 3,
        ),
        RoutineActivity(
          id: 'eat-breakfast',
          title: 'Eat breakfast',
          picture: '🥣',
          durationMinutes: 15,
        ),
        RoutineActivity(
          id: 'pack-bag',
          title: 'Pack your bag',
          picture: '🎒',
          durationMinutes: 5,
        ),
      ];

  final List<RoutineActivity> activities;
  static const _unassignedProfileId = '__unassigned__';
  final Map<String, Set<String>> _completedByProfile = {};
  String _activeProfileKey = _unassignedProfileId;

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
