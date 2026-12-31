class RoutineActivity {
  const RoutineActivity({
    required this.id,
    required this.title,
    required this.picture,
    required this.durationMinutes,
  });

  final String id;
  final String title;
  final String picture;
  final int durationMinutes;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'picture': picture,
    'durationMinutes': durationMinutes,
  };

  factory RoutineActivity.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('A saved routine activity is invalid.');
    }

    final id = json['id'];
    final title = json['title'];
    final picture = json['picture'];
    final durationMinutes = json['durationMinutes'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.trim().isEmpty ||
        picture is! String ||
        picture.isEmpty ||
        durationMinutes is! int ||
        durationMinutes < 1 ||
        durationMinutes > 120) {
      throw const FormatException('A saved routine activity is incomplete.');
    }

    return RoutineActivity(
      id: id,
      title: title,
      picture: picture,
      durationMinutes: durationMinutes,
    );
  }
}

const defaultRoutineActivities = <RoutineActivity>[
  RoutineActivity(
    id: 'brush-teeth',
    title: 'Brush your teeth',
    picture: '🪥',
    durationMinutes: 3,
  ),
  RoutineActivity(
    id: 'take-bath',
    title: 'Take a bath',
    picture: '🛁',
    durationMinutes: 15,
  ),
  RoutineActivity(
    id: 'get-dressed',
    title: 'Get dressed',
    picture: '👕',
    durationMinutes: 10,
  ),
  RoutineActivity(
    id: 'eat-breakfast',
    title: 'Eat breakfast',
    picture: '🥣',
    durationMinutes: 15,
  ),
  RoutineActivity(
    id: 'study-time',
    title: 'Study time',
    picture: '📚',
    durationMinutes: 20,
  ),
  RoutineActivity(
    id: 'bedtime',
    title: 'Get ready for bed',
    picture: '🛏️',
    durationMinutes: 10,
  ),
];
