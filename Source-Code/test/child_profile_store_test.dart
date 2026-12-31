import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:autiroutine/models/child_profile.dart';
import 'package:autiroutine/models/routine_period.dart';
import 'package:autiroutine/providers/child_profile_store.dart';
import 'package:autiroutine/providers/routine_session.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('profiles and selected profile persist on this device', () async {
    final store = ChildProfileStore();
    await store.load();
    final first = await store.addProfile(nickname: 'Milo', avatar: '🌱');
    final second = await store.addProfile(nickname: 'Ari', avatar: '🦋');
    await store.selectProfile(first.id);

    final restored = ChildProfileStore();
    await restored.load();

    expect(
      restored.profiles,
      equals([
        isA<ChildProfile>().having(
          (profile) => profile.nickname,
          'nickname',
          'Milo',
        ),
        isA<ChildProfile>().having(
          (profile) => profile.nickname,
          'nickname',
          'Ari',
        ),
      ]),
    );
    expect(restored.activeProfileId, first.id);
    expect(second.avatar, '🦋');
  });

  test('rejects empty nicknames', () async {
    final store = ChildProfileStore();
    await store.load();

    await expectLater(
      store.addProfile(nickname: '  ', avatar: '🌱'),
      throwsArgumentError,
    );
    expect(store.profiles, isEmpty);
  });

  test('profile edits persist without changing the selected profile', () async {
    final store = ChildProfileStore();
    await store.load();
    final milo = await store.addProfile(nickname: 'Milo', avatar: '🌱');
    await store.addProfile(nickname: 'Ari', avatar: '🦋');
    await store.selectProfile(milo.id);

    await store.updateProfile(
      profileId: milo.id,
      nickname: 'Milo Bear',
      avatar: '🐢',
    );
    final restored = ChildProfileStore();
    await restored.load();

    expect(restored.activeProfileId, milo.id);
    expect(restored.activeProfile?.nickname, 'Milo Bear');
    expect(restored.activeProfile?.avatar, '🐢');
    expect(restored.profiles, hasLength(2));
  });

  test(
    'rejects invalid profile edits without changing saved profiles',
    () async {
      final store = ChildProfileStore();
      await store.load();
      final milo = await store.addProfile(nickname: 'Milo', avatar: '🌱');

      await expectLater(
        store.updateProfile(profileId: milo.id, nickname: ' ', avatar: '🐢'),
        throwsArgumentError,
      );
      await expectLater(
        store.updateProfile(
          profileId: 'missing',
          nickname: 'Milo',
          avatar: '🐢',
        ),
        throwsArgumentError,
      );
      expect(store.profiles.single.nickname, 'Milo');
    },
  );

  test('keeps routine progress separate for each child in the session', () {
    final session = RoutineSession();
    session.selectProfile('milo');
    session.toggleActivity('brush-teeth');
    expect(session.completedCount, 1);

    session.selectProfile('ari');
    expect(session.completedCount, 0);
    session.toggleActivity('eat-breakfast');
    expect(session.completedCount, 1);

    session.selectProfile('milo');
    expect(session.completedCount, 1);
    expect(session.isCompleted('brush-teeth'), isTrue);
    expect(session.isCompleted('eat-breakfast'), isFalse);
  });

  test('keeps routine progress separate for each part of the day', () {
    final session = RoutineSession();
    session.selectRoutine('milo', RoutinePeriod.morning);
    session.toggleActivity('brush-teeth');
    expect(session.completedCount, 1);

    session.selectRoutine('milo', RoutinePeriod.night);
    expect(session.completedCount, 0);
    session.toggleActivity('bedtime');
    expect(session.completedCount, 1);

    session.selectRoutine('milo', RoutinePeriod.morning);
    expect(session.completedCount, 1);
    session.selectRoutine('milo', RoutinePeriod.night);
    expect(session.completedCount, 1);
  });
}
