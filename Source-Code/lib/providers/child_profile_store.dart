import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/child_profile.dart';

class ChildProfileStore extends ChangeNotifier {
  static const _storageKey = 'autiroutine.child_profiles.v1';

  List<ChildProfile> _profiles = const [];
  String? _activeProfileId;
  bool _isLoaded = false;

  List<ChildProfile> get profiles => List.unmodifiable(_profiles);
  String? get activeProfileId => _activeProfileId;
  ChildProfile? get activeProfile {
    for (final profile in _profiles) {
      if (profile.id == _activeProfileId) {
        return profile;
      }
    }
    return null;
  }

  Future<void> load() async {
    final SharedPreferences preferences;
    try {
      preferences = await SharedPreferences.getInstance();
    } on PlatformException catch (error) {
      throw ProfileStoreException(
        error.message ?? 'Local profile storage is unavailable.',
      );
    } on MissingPluginException {
      throw const ProfileStoreException(
        'Local profile storage is unavailable on this platform.',
      );
    }
    final saved = preferences.getString(_storageKey);

    if (saved != null) {
      final decoded = jsonDecode(saved);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Saved child profiles are invalid.');
      }

      final savedProfiles = decoded['profiles'];
      final savedActiveProfileId = decoded['activeProfileId'];
      if (savedProfiles is! List ||
          (savedActiveProfileId != null && savedActiveProfileId is! String)) {
        throw const FormatException('Saved child profiles are incomplete.');
      }

      _profiles = List.unmodifiable(savedProfiles.map(ChildProfile.fromJson));
      if (savedActiveProfileId is String &&
          _profiles.any((profile) => profile.id == savedActiveProfileId)) {
        _activeProfileId = savedActiveProfileId;
      } else {
        _activeProfileId = _profiles.isEmpty ? null : _profiles.first.id;
      }
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<ChildProfile> addProfile({
    required String nickname,
    required String avatar,
  }) async {
    _ensureLoaded();
    final normalizedNickname = _validateNickname(nickname);
    _validateAvatar(avatar);

    final profile = ChildProfile(
      id: '${DateTime.now().microsecondsSinceEpoch}-${_profiles.length}',
      nickname: normalizedNickname,
      avatar: avatar,
    );
    final nextProfiles = [..._profiles, profile];
    await _save(nextProfiles, profile.id);
    _profiles = List.unmodifiable(nextProfiles);
    _activeProfileId = profile.id;
    notifyListeners();
    return profile;
  }

  Future<ChildProfile> updateProfile({
    required String profileId,
    required String nickname,
    required String avatar,
  }) async {
    _ensureLoaded();
    final profileIndex = _profiles.indexWhere(
      (profile) => profile.id == profileId,
    );
    if (profileIndex == -1) {
      throw ArgumentError.value(profileId, 'profileId', 'Profile not found.');
    }

    final updatedProfile = ChildProfile(
      id: profileId,
      nickname: _validateNickname(nickname),
      avatar: _validateAvatar(avatar),
    );
    final nextProfiles = [..._profiles];
    nextProfiles[profileIndex] = updatedProfile;
    await _save(nextProfiles, _activeProfileId);
    _profiles = List.unmodifiable(nextProfiles);
    notifyListeners();
    return updatedProfile;
  }

  Future<void> selectProfile(String profileId) async {
    _ensureLoaded();
    if (!_profiles.any((profile) => profile.id == profileId)) {
      throw ArgumentError.value(profileId, 'profileId', 'Profile not found.');
    }
    if (_activeProfileId == profileId) {
      return;
    }

    await _save(_profiles, profileId);
    _activeProfileId = profileId;
    notifyListeners();
  }

  String _validateNickname(String nickname) {
    final normalizedNickname = nickname.trim();
    if (normalizedNickname.isEmpty) {
      throw ArgumentError.value(nickname, 'nickname', 'Must not be empty.');
    }
    if (normalizedNickname.length > 24) {
      throw ArgumentError.value(
        nickname,
        'nickname',
        'Must be 24 characters or fewer.',
      );
    }
    return normalizedNickname;
  }

  String _validateAvatar(String avatar) {
    if (avatar.trim().isEmpty) {
      throw ArgumentError.value(avatar, 'avatar', 'Must not be empty.');
    }
    return avatar;
  }

  Future<void> _save(
    List<ChildProfile> profiles,
    String? activeProfileId,
  ) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        _storageKey,
        jsonEncode({
          'activeProfileId': activeProfileId,
          'profiles': profiles.map((profile) => profile.toJson()).toList(),
        }),
      );
      if (!saved) {
        throw const ProfileStoreException(
          'Child profiles could not be saved on this device.',
        );
      }
    } on PlatformException catch (error) {
      throw ProfileStoreException(
        error.message ?? 'Child profiles could not be saved on this device.',
      );
    } on MissingPluginException {
      throw const ProfileStoreException(
        'Local profile storage is unavailable on this platform.',
      );
    }
  }

  void _ensureLoaded() {
    if (!_isLoaded) {
      throw StateError('Child profiles have not finished loading.');
    }
  }
}

class ProfileStoreException implements Exception {
  const ProfileStoreException(this.message);

  final String message;
}
