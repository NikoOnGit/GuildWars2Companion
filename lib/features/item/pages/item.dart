import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/info_card.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/widgets/details_card.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';
import 'package:guildwars2_companion/features/item/widgets/list_card.dart';
import 'package:guildwars2_companion/core/widgets/header.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/item/widgets/value_card.dart';

class ItemPage extends StatelessWidget {
  final Item item;
  final Skin? skin;
  final String? hero;
  final List<Item> upgradesInfo;
  final List<Item> infusionsInfo;
  final ItemSection section;

  ItemPage({
    required this.item,
    this.skin,
    this.upgradesInfo = const [],
    this.infusionsInfo = const [],
    this.hero,
    required this.section,
  });

  @override
  Widget build(BuildContext context) {
    final description = item.description;
    final effectDescription = item.details.description;
    return Scaffold(
      body: Column(
        children: <Widget>[
          _Header(item: item, skin: skin, hero: hero),
          Expanded(
            child: CompanionListView(
              children: <Widget>[
                ItemListCard(
                  title: 'Transmuted',
                  items: [item],
                  disabled: true,
                ),
                if (description != null && description.isNotEmpty)
                  CompanionInfoCard(
                    title: 'Description',
                    text: GuildWarsUtil.removeOnlyHtml(description),
                  ),
                ItemDetailsCard(item: item, section: section),
                if (item.type == 'Consumable' &&
                    effectDescription != null &&
                    effectDescription.isNotEmpty)
                  CompanionInfoCard(
                    title: 'Effect description',
                    text: GuildWarsUtil.removeFullHtml(effectDescription),
                  ),
                if (upgradesInfo.isNotEmpty)
                  ItemListCard(title: 'Upgrades', items: upgradesInfo),
                if (infusionsInfo.isNotEmpty)
                  ItemListCard(title: 'Infusions', items: infusionsInfo),
                ItemValueCard(item: item),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Item item;
  final Skin? skin;
  final String? hero;

  _Header({required this.item, required this.skin, required this.hero});

  @override
  Widget build(BuildContext context) {
    return CompanionHeader(
      includeBack: true,
      wikiName: item.name,
      child: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: 4.0),
            child: ItemBox(
              item: item,
              skin: skin,
              hero: hero,
              enablePopup: false,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(4.0),
            child: Text(
              skin?.name ?? item.name,
              style: Theme.of(context).textTheme.displayLarge,
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            GuildWarsUtil.itemTypeToName(item.type),
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
