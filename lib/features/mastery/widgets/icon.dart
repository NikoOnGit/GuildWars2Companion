import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/utils/guild_wars_icons.dart';

class MasteryIcon extends StatelessWidget {
  final String region;
  final double size;
  final Color? color;

  const MasteryIcon({required this.region, required this.size, this.color});

  @override
  Widget build(BuildContext context) {
    final asset = Assets.getMasteryAsset(region);
    return Tooltip(
      message:
          '${GuildWarsUtil.masteryName(region)} mastery point'
          '${asset == null ? ' (regional icon unavailable)' : ''}',
      child: asset == null
          ? Icon(
              GuildWarsIcons.mastery,
              size: size,
              color:
                  color ??
                  Color.lerp(
                    GuildWarsUtil.regionColor(region),
                    Colors.white,
                    0.2,
                  ),
            )
          : Image.asset(asset, width: size, height: size),
    );
  }
}
