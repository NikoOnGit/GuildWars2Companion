import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/features/character/models/crafting.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CharacterCraftingCard extends StatefulWidget {
  final List<Crafting> craftingList;

  const CharacterCraftingCard({super.key, required this.craftingList});

  @override
  State<CharacterCraftingCard> createState() => _CharacterCraftingCardState();
}

class _CharacterCraftingCardState extends State<CharacterCraftingCard> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: Colors.white, width: 2.0),
        borderRadius: BorderRadius.circular(12.0),
      ),
      margin: EdgeInsets.only(top: 16.0),
      padding: EdgeInsets.only(top: 4.0, left: 4.0, right: 4.0),
      child: Column(
        children: <Widget>[
          Text(
            AppLocalizations.of(context)!.craftingDisciplines,
            style: TextStyle(color: Colors.white, fontSize: 12.0),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          ScrollbarTheme(
            data: const ScrollbarThemeData(
              thumbColor: WidgetStatePropertyAll(Colors.white70),
            ),
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: widget.craftingList
                      .where(
                        (c) => GuildWarsUtil.validDisciplines().contains(
                          c.discipline,
                        ),
                      )
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
                          child: Column(
                            children: [
                              Image.asset(
                                Assets.getCraftingDisciplineAsset(c.discipline),
                              ),
                              Text(
                                c.rating.toString(),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
