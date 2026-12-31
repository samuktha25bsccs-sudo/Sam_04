import 'routine_period.dart';

class ActivityReminder {
  const ActivityReminder({
    required this.id,
    required this.profileId,
    required this.profileName,
    required this.period,
    required this.activityId,
    required this.activityTitle,
    required this.activityPicture,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  final int id;
  final String profileId;
  final String profileName;
  final RoutinePeriod period;
  final String activityId;
  final String activityTitle;
  final String activityPicture;
  final int hour;
  final int minute;
  final bool enabled;

  ActivityReminder copyWith({bool? enabled}) => ActivityReminder(
    id: id,
    profileId: profileId,
    profileName: profileName,
    period: period,
    activityId: activityId,
    activityTitle: activityTitle,
    activityPicture: activityPicture,
    hour: hour,
    minute: minute,
    enabled: enabled ?? this.enabled,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'profileId': profileId,
    'profileName': profileName,
    'period': period.name,
    'activityId': activityId,
    'activityTitle': activityTitle,
    'activityPicture': activityPicture,
    'hour': hour,
    'minute': minute,
    'enabled': enabled,
  };

  factory ActivityReminder.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('A saved activity reminder is invalid.');
    }

    final id = json['id'];
    final profileId = json['profileId'];
    final profileName = json['profileName'];
    final period = json['period'];
    final activityId = json['activityId'];
    final activityTitle = json['activityTitle'];
    final activityPicture = json['activityPicture'];
    final hour = json['hour'];
    final minute = json['minute'];
    final enabled = json['enabled'];
    final routinePeriod = RoutinePeriod.values
        .where((value) => value.name == period)
        .firstOrNull;

    if (id is! int ||
        id < 1 ||
        profileId is! String ||
        profileId.isEmpty ||
        profileName is! String ||
        profileName.trim().isEmpty ||
        routinePeriod == null ||
        activityId is! String ||
        activityId.isEmpty ||
        activityTitle is! String ||
        activityTitle.trim().isEmpty ||
        activityPicture is! String ||
        activityPicture.isEmpty ||
        hour is! int ||
        hour < 0 ||
        hour > 23 ||
        minute is! int ||
        minute < 0 ||
        minute > 59 ||
        enabled is! bool) {
      throw const FormatException('A saved activity reminder is incomplete.');
    }

    return ActivityReminder(
      id: id,
      profileId: profileId,
      profileName: profileName,
      period: routinePeriod,
      activityId: activityId,
      activityTitle: activityTitle,
      activityPicture: activityPicture,
      hour: hour,
      minute: minute,
      enabled: enabled,
    );
  }
}
