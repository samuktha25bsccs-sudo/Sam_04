import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/routine_activity.dart';
import '../models/routine_period.dart';

class TeacherWorkspaceStore extends ChangeNotifier {
  static const _storageKey = 'autiroutine.teacher_workspace.v1';

  Set<String> _assignedProfileIds = {};
  Map<String, Map<RoutinePeriod, List<RoutineActivity>>> _routineOverrides = {};
  bool _isLoaded = false;

  Set<String> get assignedProfileIds => Set.unmodifiable(_assignedProfileIds);
  bool get isLoaded => _isLoaded;

  bool isAssigned(String profileId) => _assignedProfileIds.contains(profileId);

  List<RoutineActivity> activitiesFor(
    String profileId, {
    RoutinePeriod period = RoutinePeriod.morning,
  }) =>
      _routineOverrides[profileId]?[period] ??
      defaultRoutineActivitiesFor(period);

  Future<void> load() async {
    final preferences = await _getPreferences();
    final saved = preferences.getString(_storageKey);

    if (saved != null) {
      final decoded = jsonDecode(saved);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Saved teacher workspace is invalid.');
      }

      final savedAssignments = decoded['assignedProfileIds'];
      final savedRoutines = decoded['routineOverrides'];
      if (savedAssignments is! List || savedRoutines is! Map<String, dynamic>) {
        throw const FormatException('Saved teacher workspace is incomplete.');
      }
      if (savedAssignments.any((id) => id is! String || id.isEmpty)) {
        throw const FormatException('A saved child assignment is invalid.');
      }

      _assignedProfileIds = Set<String>.from(savedAssignments);
      _routineOverrides = {
        for (final entry in savedRoutines.entries)
          entry.key: _parseRoutineOverrides(entry.value),
      };
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setAssigned(String profileId, bool assigned) async {
    _ensureLoaded();
    if (profileId.isEmpty) {
      throw ArgumentError.value(profileId, 'profileId', 'Must not be empty.');
    }
    if (isAssigned(profileId) == assigned) {
      return;
    }

    final nextAssignments = {..._assignedProfileIds};
    if (assigned) {
      nextAssignments.add(profileId);
    } else {
      nextAssignments.remove(profileId);
    }
    await _save(nextAssignments, _routineOverrides);
    _assignedProfileIds = nextAssignments;
    notifyListeners();
  }

  Future<void> saveRoutine(
    String profileId,
    List<RoutineActivity> activities, {
    RoutinePeriod period = RoutinePeriod.morning,
  }) async {
    _ensureLoaded();
    if (!isAssigned(profileId)) {
      throw ArgumentError.value(
        profileId,
        'profileId',
        'Assign the child before editing their routine.',
      );
    }
    await saveRoutineForProfile(profileId, activities, period: period);
  }

  Future<void> saveRoutineForProfile(
    String profileId,
    List<RoutineActivity> activities, {
    RoutinePeriod period = RoutinePeriod.morning,
  }) async {
    _ensureLoaded();
    if (profileId.isEmpty) {
      throw ArgumentError.value(profileId, 'profileId', 'Must not be empty.');
    }
    _validateRoutine(activities);

    final nextProfileRoutines = <RoutinePeriod, List<RoutineActivity>>{
      ...?_routineOverrides[profileId],
      period: List.unmodifiable(activities),
    };
    final nextRoutines = <String, Map<RoutinePeriod, List<RoutineActivity>>>{
      ..._routineOverrides,
      profileId: nextProfileRoutines,
    };
    await _save(_assignedProfileIds, nextRoutines);
    _routineOverrides = nextRoutines;
    notifyListeners();
  }

  List<RoutineActivity> _parseRoutine(Object? value) {
    if (value is! List) {
      throw const FormatException('A saved child routine is invalid.');
    }
    final activities = value
        .map<RoutineActivity>(RoutineActivity.fromJson)
        .toList();
    _validateRoutine(activities);
    return List.unmodifiable(activities);
  }

  Map<RoutinePeriod, List<RoutineActivity>> _parseRoutineOverrides(
    Object? value,
  ) {
    if (value is List) {
      return {RoutinePeriod.morning: _parseRoutine(value)};
    }
    if (value is! Map<String, dynamic>) {
      throw const FormatException('A saved child routine is invalid.');
    }

    return {
      for (final entry in value.entries)
        _parsePeriod(entry.key): _parseRoutine(entry.value),
    };
  }

  RoutinePeriod _parsePeriod(String value) {
    for (final period in RoutinePeriod.values) {
      if (period.name == value) {
        return period;
      }
    }
    throw FormatException('Unknown saved routine period: $value.');
  }

  void _validateRoutine(List<RoutineActivity> activities) {
    if (activities.isEmpty) {
      throw ArgumentError.value(activities, 'activities', 'Must not be empty.');
    }
    final ids = activities.map((activity) => activity.id).toSet();
    if (ids.length != activities.length) {
      throw ArgumentError.value(
        activities,
        'activities',
        'Activity identifiers must be unique.',
      );
    }
    for (final activity in activities) {
      final stepIds = activity.steps.map((step) => step.id).toSet();
      if (stepIds.length != activity.steps.length) {
        throw ArgumentError.value(
          activity.steps,
          'steps',
          'Step identifiers must be unique within an activity.',
        );
      }
      if (activity.steps.any(
        (step) =>
            step.id.isEmpty ||
            step.instruction.trim().isEmpty ||
            step.picture.trim().isEmpty,
      )) {
        throw ArgumentError.value(
          activity.steps,
          'steps',
          'Each step needs a picture and a simple instruction.',
        );
      }
    }
  }

  Future<SharedPreferences> _getPreferences() async {
    try {
      return await SharedPreferences.getInstance();
    } on PlatformException catch (error) {
      throw TeacherWorkspaceException(
        error.message ?? 'Local teacher workspace is unavailable.',
      );
    } on MissingPluginException {
      throw const TeacherWorkspaceException(
        'Local teacher workspace is unavailable on this platform.',
      );
    }
  }

  Future<void> _save(
    Set<String> assignedProfileIds,
    Map<String, Map<RoutinePeriod, List<RoutineActivity>>> routineOverrides,
  ) async {
    final preferences = await _getPreferences();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode({
        'assignedProfileIds': assignedProfileIds.toList(),
        'routineOverrides': {
          for (final entry in routineOverrides.entries)
            entry.key: {
              for (final routine in entry.value.entries)
                routine.key.name: routine.value
                    .map((activity) => activity.toJson())
                    .toList(),
            },
        },
      }),
    );
    if (!saved) {
      throw const TeacherWorkspaceException(
        'Teacher assignments could not be saved on this device.',
      );
    }
  }

  void _ensureLoaded() {
    if (!_isLoaded) {
      throw StateError('Teacher workspace has not finished loading.');
    }
  }
}

class TeacherWorkspaceException implements Exception {
  const TeacherWorkspaceException(this.message);

  final String message;
}
