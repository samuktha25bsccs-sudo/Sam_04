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
  final Set<String> _completedIds = {};

  int get completedCount => _completedIds.length;
  int get totalCount => activities.length;
  int get stars => completedCount;

  bool isCompleted(String activityId) => _completedIds.contains(activityId);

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
