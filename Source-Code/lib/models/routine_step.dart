class RoutineStep {
  const RoutineStep({
    required this.id,
    required this.instruction,
    required this.picture,
  });

  final String id;
  final String instruction;
  final String picture;

  Map<String, String> toJson() => {
    'id': id,
    'instruction': instruction,
    'picture': picture,
  };

  factory RoutineStep.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('A saved routine step is invalid.');
    }

    final id = json['id'];
    final instruction = json['instruction'];
    final picture = json['picture'];
    if (id is! String ||
        id.isEmpty ||
        instruction is! String ||
        instruction.trim().isEmpty ||
        picture is! String ||
        picture.trim().isEmpty) {
      throw const FormatException('A saved routine step is incomplete.');
    }

    return RoutineStep(
      id: id,
      instruction: instruction.trim(),
      picture: picture,
    );
  }
}
