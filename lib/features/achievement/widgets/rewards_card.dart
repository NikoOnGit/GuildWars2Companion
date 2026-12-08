import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/card.dart';
import 'package:guildwars2_companion/core/widgets/coin.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';
import 'package:guildwars2_companion/features/mastery/widgets/icon.dart';

class AchievementRewardsCard extends StatelessWidget {
  final Achievement achievement;

  AchievementRewardsCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return CompanionCard(
      child: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(bottom: 8.0),
            child: Text(
              'Rewards',
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ),
          Column(
            children: achievement.rewards.map((r) {
              switch (r.type) {
                case 'Coins':
                  return Row(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: r.count == null
                            ? Text('Coins unavailable')
                            : CompanionCoin(r.count!),
                      ),
                    ],
                  );
                case 'Item':
                  return Row(
                    children: <Widget>[
                      ItemBox(
                        item: r.item,
                        hero: '${r.id} ${achievement.rewards.indexOf(r)}',
                        quantity: r.count ?? 1,
                        size: 40.0,
                      ),
                      Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Text(
                          r.item?.name ?? 'Item unavailable',
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  );
                case 'Mastery':
                  return Row(
                    children: <Widget>[
                      if (r.region != null)
                        Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: MasteryIcon(region: r.region!, size: 32.0),
                        ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Text(
                            r.region == null
                                ? 'Mastery point'
                                : '${GuildWarsUtil.masteryName(r.region!)} Mastery point',
                            style: Theme.of(context).textTheme.bodyLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  );
                case 'Title':
                  return Row(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Image.asset(
                          Assets.progressionTitle,
                          height: 32.0,
                          width: 32.0,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Text(
                          r.title?.name ?? 'Title unavailable',
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  );
              }

              return Container();
            }).toList(),
          ),
        ],
      ),
    );
  }
}
