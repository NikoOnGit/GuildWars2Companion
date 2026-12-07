enum WizardsVaultPeriod { daily, weekly, special }

class WizardsVaultObjectives {
  final List<WizardsVaultObjective> objectives;
  final WizardsVaultMeta? meta;

  WizardsVaultObjectives({required this.objectives, this.meta});

  factory WizardsVaultObjectives.fromJson(
    Map<String, dynamic> json,
    WizardsVaultPeriod period,
  ) {
    final objectives = (json['objectives'] as List)
        .map((value) => WizardsVaultObjective.fromJson(value))
        .toList();
    return WizardsVaultObjectives(
      objectives: objectives,
      meta: period == WizardsVaultPeriod.special
          ? null
          : WizardsVaultMeta.fromJson(json),
    );
  }
}

class WizardsVaultObjective {
  final int id;
  final String title;
  final String track;
  final int acclaim;
  final int progressCurrent;
  final int progressComplete;
  final bool claimed;

  WizardsVaultObjective({
    required this.id,
    required this.title,
    required this.track,
    required this.acclaim,
    required this.progressCurrent,
    required this.progressComplete,
    required this.claimed,
  });

  factory WizardsVaultObjective.fromJson(Map<String, dynamic> json) =>
      WizardsVaultObjective(
        id: json['id'] as int,
        title: json['title'] as String,
        track: json['track'] as String,
        acclaim: json['acclaim'] as int,
        progressCurrent: json['progress_current'] as int,
        progressComplete: json['progress_complete'] as int,
        claimed: json['claimed'] as bool,
      );
}

class WizardsVaultMeta {
  final int progressCurrent;
  final int progressComplete;
  final int rewardItemId;
  final int rewardAstral;
  final bool rewardClaimed;

  WizardsVaultMeta({
    required this.progressCurrent,
    required this.progressComplete,
    required this.rewardItemId,
    required this.rewardAstral,
    required this.rewardClaimed,
  });

  factory WizardsVaultMeta.fromJson(Map<String, dynamic> json) =>
      WizardsVaultMeta(
        progressCurrent: json['meta_progress_current'] as int,
        progressComplete: json['meta_progress_complete'] as int,
        rewardItemId: json['meta_reward_item_id'] as int,
        rewardAstral: json['meta_reward_astral'] as int,
        rewardClaimed: json['meta_reward_claimed'] as bool,
      );
}
