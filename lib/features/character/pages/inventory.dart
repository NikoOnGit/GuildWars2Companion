import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/card.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/bags.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/widgets/details_builder.dart';
import 'package:guildwars2_companion/features/character/widgets/metadata_unavailable.dart';
import 'package:guildwars2_companion/features/bank/widgets/bank_item_box.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class InventoryPage extends StatelessWidget {
  final Character _character;

  InventoryPage(this._character);

  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.indigo,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: AppLocalizations.of(context)!.inventory,
          color: Colors.indigo,
        ),
        body: CharacterDetailsBuilder(
          characterName: _character.name,
          section: CharacterDetailsSection.items,
          builder: (context, character) {
            return RefreshIndicator(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              color: Theme.of(context).cardColor,
              onRefresh: () async {
                BlocProvider.of<CharacterBloc>(
                  context,
                ).add(RefreshCharacterDetailsEvent());
                await Future.delayed(Duration(milliseconds: 200), () {});
              },
              child: CompanionListView(
                children: [
                  if (character.bags.any(
                    (bag) =>
                        bag.itemInfo == null ||
                        bag.inventory.any((item) => item.metadataIncomplete),
                  ))
                    const CharacterMetadataUnavailable(),
                  ...character.bags
                      .map(
                        (b) => _InventoryBag(
                          bag: b,
                          index: character.bags.indexOf(b),
                        ),
                      )
                      .toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InventoryBag extends StatelessWidget {
  final Bags bag;
  final int index;

  _InventoryBag({required this.bag, required this.index});

  @override
  Widget build(BuildContext context) {
    List<InventoryItem> inventory = bag.inventory
        .where((i) => i.id != -1)
        .toList();

    return CompanionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 45,
                  height: 45,
                  child: FittedBox(
                    child: BankItemBox(
                      id: bag.id,
                      quantity: 1,
                      item: bag.itemInfo,
                      hero: '$index ${bag.id}',
                      section: ItemSection.INVENTORY,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      bag.itemInfo?.name ??
                          AppLocalizations.of(context)!.bagUnavailable,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                Text(
                  '${inventory.length}/${bag.size}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontStyle: inventory.length == bag.size
                        ? FontStyle.italic
                        : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
          if (inventory.length > 0) Divider(height: 2, thickness: 1),
          if (inventory.length > 0)
            Container(
              width: double.infinity,
              margin: EdgeInsets.all(8.0),
              child: Wrap(
                spacing: 4.0,
                runSpacing: 4.0,
                children: inventory
                    .where((i) => i.id != -1)
                    .map(
                      (i) => BankItemBox(
                        id: i.id,
                        item: i.itemInfo,
                        skin: i.skinInfo,
                        hero: '$index ${inventory.indexOf(i)} ${i.id}',
                        upgradesInfo: i.upgradesInfo,
                        infusionsInfo: i.infusionsInfo,
                        quantity: i.count,
                        charges: i.charges,
                        incomplete: i.metadataIncomplete,
                        section: ItemSection.INVENTORY,
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}
