import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_progress.dart';

void main() {
  test('achievement handles absent optional API and cache fields', () {
    final achievement = Achievement.fromJson({
      'id': 1,
      'name': 'Test achievement',
      'tiers': [
        {'count': 10, 'points': 1},
      ],
    });

    expect(achievement.icon, isNull);
    expect(achievement.prerequisites, isEmpty);
    expect(achievement.bits, isEmpty);
    expect(achievement.rewards, isEmpty);
    expect(achievement.progress, isNull);

    final fromCache = Achievement.fromDb(achievement.toDb());
    expect(fromCache.prerequisites, isEmpty);
    expect(fromCache.tiers.single.points, 1);
    expect(fromCache.bits, isEmpty);
  });

  test(
    'typed achievement bits and rewards survive JSON and cache round trips',
    () {
      final achievement = Achievement.fromJson({
        'id': 2,
        'name': 'Collection',
        'prerequisites': [3, 4],
        'bits': [
          {'type': 'Text', 'text': 'Find it'},
          {'type': 'Item', 'id': 10},
        ],
        'rewards': [
          {'type': 'Title', 'id': 13},
          {'type': 'Mastery', 'region': 'Tyria'},
        ],
      });

      for (final copy in [
        Achievement.fromJson(achievement.toJson()),
        Achievement.fromDb(achievement.toDb()),
      ]) {
        expect(copy.prerequisites, [3, 4]);
        expect(copy.bits.first.text, 'Find it');
        expect(copy.bits.first.id, isNull);
        expect(copy.bits.last.id, 10);
        expect(copy.rewards.first.count, isNull);
        expect(copy.rewards.last.region, 'Tyria');
      }
    },
  );

  test('blank achievement bits preserve their position through the cache', () {
    final achievement = Achievement.fromJson({
      'id': 3,
      'name': 'Collection',
      'bits': [
        {'type': 'Item', 'id': 10},
        <String, dynamic>{},
        {'type': 'Text', 'text': 'Find it'},
      ],
    });

    final copy = Achievement.fromDb(achievement.toDb());
    expect(copy.bits, hasLength(3));
    expect(copy.bits[1].type, isNull);
    expect(copy.bits[2].text, 'Find it');
  });

  test(
    'progress accepts missing optional fields without inventing progress',
    () {
      final progress = AchievementProgress.fromJson({'id': 1, 'done': true});
      expect(progress.bits, isEmpty);
      expect(progress.current, isNull);
      expect(progress.max, isNull);
      expect(progress.repeated, 0);
      expect(progress.unlocked, isNull);
      expect(AchievementProgress.fromJson(progress.toJson()).done, isTrue);
    },
  );

  test('points handle missing progress, repeat caps and recalculation', () {
    final achievement = Achievement(
      id: 1,
      name: 'Repeatable',
      pointCap: 20,
      tiers: [
        AchievementTiers(count: 10, points: 5),
        AchievementTiers(count: 20, points: 5),
      ],
    );
    achievement.updatePoints();
    expect(achievement.progress, isNull);
    expect(achievement.maxPoints, 20);

    final progress = AchievementProgress(
      id: 1,
      done: false,
      current: 10,
      repeated: 2,
    );
    achievement.progress = progress;
    achievement.updatePoints();
    expect(progress.points, 20);
    expect(progress.done, isTrue);
    achievement.updatePoints();
    expect(progress.points, 20);

    progress.repeated = 0;
    achievement.updatePoints();
    expect(progress.points, 5);
    expect(progress.done, isFalse);
  });
}
