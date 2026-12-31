import 'routine_period.dart';
import 'routine_step.dart';

class RoutineActivity {
  const RoutineActivity({
    required this.id,
    required this.title,
    required this.picture,
    required this.durationMinutes,
    this.steps = const [],
  });

  final String id;
  final String title;
  final String picture;
  final int durationMinutes;
  final List<RoutineStep> steps;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'picture': picture,
    'durationMinutes': durationMinutes,
    'steps': steps.map((step) => step.toJson()).toList(),
  };

  factory RoutineActivity.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('A saved routine activity is invalid.');
    }

    final id = json['id'];
    final title = json['title'];
    final picture = json['picture'];
    final durationMinutes = json['durationMinutes'];
    final savedSteps = json['steps'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.trim().isEmpty ||
        picture is! String ||
        picture.isEmpty ||
        durationMinutes is! int ||
        durationMinutes < 1 ||
        durationMinutes > 120 ||
        (savedSteps != null && savedSteps is! List)) {
      throw const FormatException('A saved routine activity is incomplete.');
    }
    final steps = savedSteps == null
        ? const <RoutineStep>[]
        : savedSteps.map<RoutineStep>(RoutineStep.fromJson).toList();
    if (steps.map((step) => step.id).toSet().length != steps.length) {
      throw const FormatException(
        'Saved routine step identifiers are not unique.',
      );
    }

    return RoutineActivity(
      id: id,
      title: title,
      picture: picture,
      durationMinutes: durationMinutes,
      steps: List.unmodifiable(steps),
    );
  }
}

const morningRoutineActivities = <RoutineActivity>[
  RoutineActivity(
    id: 'brush-teeth',
    title: 'Brush your teeth',
    picture: '🪥',
    durationMinutes: 3,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Put toothpaste on your toothbrush.',
        picture: '🪥',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Brush the front, back, and top of each tooth.',
        picture: '🫧',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Rinse your mouth and put the toothbrush away.',
        picture: '💧',
      ),
    ],
  ),
  RoutineActivity(
    id: 'take-bath',
    title: 'Take a bath',
    picture: '🛁',
    durationMinutes: 15,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Get your towel and clean clothes.',
        picture: '🧺',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Wash your body with soap and water.',
        picture: '🧼',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Rinse, dry off, and put on your clothes.',
        picture: '🛁',
      ),
    ],
  ),
  RoutineActivity(
    id: 'get-dressed',
    title: 'Get dressed',
    picture: '👕',
    durationMinutes: 10,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Choose clothes for today.',
        picture: '👕',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Put on your shirt, pants, and socks.',
        picture: '🧦',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your pajamas in the laundry basket.',
        picture: '🧺',
      ),
    ],
  ),
  RoutineActivity(
    id: 'eat-breakfast',
    title: 'Eat breakfast',
    picture: '🥣',
    durationMinutes: 15,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Sit at your breakfast place.',
        picture: '🪑',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Eat your breakfast.',
        picture: '🥣',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your dishes by the sink.',
        picture: '🍽️',
      ),
    ],
  ),
  RoutineActivity(
    id: 'pack-bag',
    title: 'Pack your bag',
    picture: '🎒',
    durationMinutes: 5,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Check what you need to bring.',
        picture: '📋',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Put your books and water bottle in your bag.',
        picture: '📚',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Close your bag and place it by the door.',
        picture: '🎒',
      ),
    ],
  ),
];

const afternoonRoutineActivities = <RoutineActivity>[
  RoutineActivity(
    id: 'eat-lunch',
    title: 'Eat lunch',
    picture: '🥪',
    durationMinutes: 20,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Wash your hands before eating.',
        picture: '🧼',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Sit down and eat your lunch.',
        picture: '🥪',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your dishes by the sink.',
        picture: '🍽️',
      ),
    ],
  ),
  RoutineActivity(
    id: 'study-time',
    title: 'Study time',
    picture: '📚',
    durationMinutes: 20,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Get your books and pencils ready.',
        picture: '✏️',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Work on one task at a time.',
        picture: '📚',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your supplies away.',
        picture: '🎒',
      ),
    ],
  ),
  RoutineActivity(
    id: 'outside-play',
    title: 'Play outside',
    picture: '⚽',
    durationMinutes: 30,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Put on your shoes and get ready.',
        picture: '👟',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Choose a safe game to play.',
        picture: '⚽',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Come inside when play time is over.',
        picture: '🏠',
      ),
    ],
  ),
  RoutineActivity(
    id: 'water-break',
    title: 'Have some water',
    picture: '💧',
    durationMinutes: 5,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Get your cup or water bottle.',
        picture: '🥤',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Take a drink of water.',
        picture: '💧',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your cup or bottle back.',
        picture: '🧴',
      ),
    ],
  ),
];

const eveningRoutineActivities = <RoutineActivity>[
  RoutineActivity(
    id: 'evening-snack',
    title: 'Have a snack',
    picture: '🍎',
    durationMinutes: 10,
    steps: [
      RoutineStep(id: 'step-1', instruction: 'Choose a snack.', picture: '🍎'),
      RoutineStep(
        id: 'step-2',
        instruction: 'Sit and eat your snack.',
        picture: '🍽️',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your dishes away.',
        picture: '🧺',
      ),
    ],
  ),
  RoutineActivity(
    id: 'play-time',
    title: 'Play time',
    picture: '🧸',
    durationMinutes: 30,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Choose a toy or game.',
        picture: '🧸',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Play with your toy or game.',
        picture: '🎲',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your toys away.',
        picture: '🧺',
      ),
    ],
  ),
  RoutineActivity(
    id: 'eat-dinner',
    title: 'Eat dinner',
    picture: '🍲',
    durationMinutes: 20,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Wash your hands and sit at the table.',
        picture: '🧼',
      ),
      RoutineStep(id: 'step-2', instruction: 'Eat your dinner.', picture: '🍲'),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your dishes by the sink.',
        picture: '🍽️',
      ),
    ],
  ),
  RoutineActivity(
    id: 'tidy-toys',
    title: 'Tidy up toys',
    picture: '🧹',
    durationMinutes: 10,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Put blocks and small toys in their box.',
        picture: '🧸',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Put books back on the shelf.',
        picture: '📚',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Check that the floor is clear.',
        picture: '✨',
      ),
    ],
  ),
];

const nightRoutineActivities = <RoutineActivity>[
  RoutineActivity(
    id: 'brush-teeth-night',
    title: 'Brush your teeth',
    picture: '🪥',
    durationMinutes: 3,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Put toothpaste on your toothbrush.',
        picture: '🪥',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Brush the front, back, and top of each tooth.',
        picture: '🫧',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Rinse your mouth and put the toothbrush away.',
        picture: '💧',
      ),
    ],
  ),
  RoutineActivity(
    id: 'put-on-pajamas',
    title: 'Put on pajamas',
    picture: '👕',
    durationMinutes: 5,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Get your pajamas.',
        picture: '👕',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Change into your pajamas.',
        picture: '🩳',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put your clothes in the laundry basket.',
        picture: '🧺',
      ),
    ],
  ),
  RoutineActivity(
    id: 'story-time',
    title: 'Read a bedtime story',
    picture: '📖',
    durationMinutes: 10,
    steps: [
      RoutineStep(id: 'step-1', instruction: 'Choose a book.', picture: '📖'),
      RoutineStep(
        id: 'step-2',
        instruction: 'Read the book or listen to a story.',
        picture: '👂',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Put the book back.',
        picture: '📚',
      ),
    ],
  ),
  RoutineActivity(
    id: 'bedtime',
    title: 'Get ready for bed',
    picture: '🛏️',
    durationMinutes: 10,
    steps: [
      RoutineStep(
        id: 'step-1',
        instruction: 'Use the bathroom and wash your hands.',
        picture: '🚿',
      ),
      RoutineStep(
        id: 'step-2',
        instruction: 'Get into bed and find a comfortable position.',
        picture: '🛏️',
      ),
      RoutineStep(
        id: 'step-3',
        instruction: 'Turn off the light and rest.',
        picture: '🌙',
      ),
    ],
  ),
];

const defaultRoutineActivities = morningRoutineActivities;

List<RoutineActivity> defaultRoutineActivitiesFor(RoutinePeriod period) =>
    switch (period) {
      RoutinePeriod.morning => morningRoutineActivities,
      RoutinePeriod.afternoon => afternoonRoutineActivities,
      RoutinePeriod.evening => eveningRoutineActivities,
      RoutinePeriod.night => nightRoutineActivities,
    };
