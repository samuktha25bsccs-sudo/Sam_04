class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.nickname,
    required this.avatar,
  });

  final String id;
  final String nickname;
  final String avatar;

  Map<String, String> toJson() => {
    'id': id,
    'nickname': nickname,
    'avatar': avatar,
  };

  factory ChildProfile.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('A saved child profile is invalid.');
    }

    final id = json['id'];
    final nickname = json['nickname'];
    final avatar = json['avatar'];
    if (id is! String ||
        id.isEmpty ||
        nickname is! String ||
        nickname.trim().isEmpty ||
        avatar is! String ||
        avatar.isEmpty) {
      throw const FormatException('A saved child profile is incomplete.');
    }

    return ChildProfile(id: id, nickname: nickname, avatar: avatar);
  }
}
