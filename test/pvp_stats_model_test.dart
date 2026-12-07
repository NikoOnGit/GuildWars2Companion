import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/pvp/models/stats.dart';

void main() {
  test('absent profession and ladder statistics remain absent', () {
    final stats = PvpStats.fromJson({
      'pvp_rank': 5,
      'pvp_rank_points': 6513,
      'pvp_rank_rollovers': 0,
      'professions': {
        'ranger': {
          'wins': 3,
          'losses': 4,
          'desertions': 0,
          'byes': 0,
          'forfeits': 0,
        },
      },
      'ladders': {
        '2v2ranked': {
          'wins': 2,
          'losses': 1,
          'desertions': 0,
          'byes': 0,
          'forfeits': 0,
        },
        '3v3ranked': {
          'wins': 5,
          'losses': 1,
          'desertions': 0,
          'byes': 0,
          'forfeits': 0,
        },
        'ctfranked': {
          'wins': 6,
          'losses': 2,
          'desertions': 0,
          'byes': 0,
          'forfeits': 0,
        },
      },
    });
    final restored = PvpStats.fromJson(stats.toJson());
    expect(restored.aggregate, isNull);
    expect(restored.professions!.ranger!.wins, 3);
    expect(restored.professions!.guardian, isNull);
    expect(restored.ladders!.ranked, isNull);
    expect(restored.ladders!.ranked2v2!.wins, 2);
    expect(restored.ladders!.ranked3v3!.wins, 5);
    expect(restored.ladders!.ctfranked!.wins, 6);
  });
}
