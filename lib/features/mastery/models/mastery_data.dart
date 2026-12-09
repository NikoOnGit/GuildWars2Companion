import 'package:guildwars2_companion/features/mastery/models/mastery.dart';

class MasteryData {
  final List<Mastery> masteries;
  final int? masteryLevel;
  final bool progressUnavailable;

  MasteryData({
    required this.masteries,
    this.masteryLevel,
    this.progressUnavailable = false,
  });
}
