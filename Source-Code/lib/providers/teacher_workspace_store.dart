import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/routine_activity.dart';

class TeacherWorkspaceStore extends ChangeNotifier {
  static const _storageKey = 'autiroutine.teacher_workspace.v1';

  Set<String> _assignedProfileIds = {};
  Map<String, List<RoutineActivity>> _routineOverrides = {};
  bool _isLoaded = false;

  Set<String> get assignedProfileIds => Set.unmodifiable(_assignedProfileIds);
  bool get isLoaded => _isLoaded;

  bool isAssigned(String profileId) => _assignedProfileIds.contains(profileId);

  List<RoutineActivity> activitiesFor(String profileId) =>
      _routineOverrides[profileId] ?? defaultRoutineActivities;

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
      _routineOverrides = <String, List<RoutineActivity>>{
        for (final entry in savedRoutines.entries)
          entry.key: _parseRoutine(entry.value),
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
    List<RoutineActivity> activities,
  ) async {
    _ensureLoaded();
    if (!isAssigned(profileId)) {
      throw ArgumentError.value(
        profileId,
        'profileId',
        'Assign the child before editing their routine.',
      );
    }
    _validateRoutine(activities);

    final nextRoutines = <String, List<RoutineActivity>>{
      ..._routineOverrides,
      profileId: List.unmodifiable(activities),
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
    Map<String, List<RoutineActivity>> routineOverrides,
  ) async {
    final preferences = await _getPreferences();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode({
        'assignedProfileIds': assignedProfileIds.toList(),
        'routineOverrides': {
          for (final entry in routineOverrides.entries)
            entry.key: entry.value
                .map((activity) => activity.toJson())
                .toList(),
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
