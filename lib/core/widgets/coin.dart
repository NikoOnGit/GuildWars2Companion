import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';

class CompanionCoin extends StatelessWidget {
  final int coin;
  final double innerPadding;
  final Color color;
  final bool includeZero;

  CompanionCoin(
    this.coin, {
    this.innerPadding = 4.0,
    this.color = Colors.black,
    this.includeZero = true,
  });

  @override
  Widget build(BuildContext context) {
    final currency = _getCoin(coin);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: currency
          .map(
            (c) => Padding(
              padding: currency.indexOf(c) > 0
                  ? EdgeInsets.only(left: innerPadding)
                  : EdgeInsets.zero,
              child: Row(
                children: <Widget>[
                  Text(
                    GuildWarsUtil.intToString(c.$1),
                    style: Theme.of(context).brightness == Brightness.light
                        ? Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(color: color)
                        : Theme.of(context).textTheme.bodyLarge,
                  ),
                  Container(
                    width: 16.0,
                    height: 16.0,
                    margin: EdgeInsets.only(left: innerPadding),
                    child: Image.asset(c.$2),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  List<(int, String)> _getCoin(int coin) {
    int gold = coin ~/ 10000;
    int silver = (coin - (gold * 10000)) ~/ 100;
    int copper = (coin - (gold * 10000) - (silver * 100));

    return [
      if (gold > 0) (gold, Assets.coinGold),
      if (silver > 0 || (gold > 0 && includeZero)) (silver, Assets.coinSilver),
      if (includeZero || copper > 0) (copper, Assets.coinCopper),
    ];
  }
}
