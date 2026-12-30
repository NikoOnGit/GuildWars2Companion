import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/utils/guild_wars_icons.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/header.dart';
import 'package:guildwars2_companion/core/widgets/info_box.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/character/pages/build.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/pages/build_selection.dart';
import 'package:guildwars2_companion/features/character/pages/equipment.dart';
import 'package:guildwars2_companion/features/character/pages/equipment_selection.dart';
import 'package:guildwars2_companion/features/character/pages/inventory.dart';
import 'package:guildwars2_companion/features/character/widgets/crafting_card.dart';
import 'package:guildwars2_companion/features/character/widgets/birthday_card.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CharacterPage extends StatelessWidget {
  final Character _character;

  CharacterPage(this._character);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CharacterBloc, CharacterState>(
      builder: (context, state) {
        final character = state is LoadedCharactersState
            ? state.characters
                  .where((c) => c.name == _character.name)
                  .firstOrNull
            : _character;
        if (character == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context)!.characterUnavailable),
            ),
            body: Center(
              child: CompanionError(
                title: 'the character',
                localizedMessage: AppLocalizations.of(
                  context,
                )!.errorLoadingCharacter,
                onTryAgain: () =>
                    context.read<CharacterBloc>().add(LoadCharactersEvent()),
              ),
            ),
          );
        }
        return _buildPage(context, character);
      },
    );
  }

  Widget _buildPage(BuildContext context, Character character) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: character.professionColor,
      child: Scaffold(
        body: Column(
          children: <Widget>[
            CompanionHeader(
              includeBack: true,
              color: character.professionColor,
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 28,
                        height: 28,
                        child: Hero(
                          child: ColorFiltered(
                            child: CompanionCachedImage(
                              imageUrl: character.professionInfo?.iconBig,
                              color: Colors.white,
                              iconSize: 20,
                              fit: BoxFit.contain,
                            ),
                            colorFilter: ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcATop,
                            ),
                          ),
                          tag: character.name,
                        ),
                      ),
                      Text(
                        character.name,
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                  if (character.titleName != null &&
                      character.titleName!.isNotEmpty)
                    Text(
                      character.titleName!,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                    ),
                  if (character.titleDetailsIncomplete)
                    Text(
                      strings.characterTitleUnavailable('${character.title}'),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                    ),
                  Container(height: 8.0),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final boxWidth = ((constraints.maxWidth - 16) / 3).clamp(
                        0.0,
                        100.0,
                      );
                      final gap = (constraints.maxWidth - boxWidth * 3) / 4;
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              CompanionInfoBox(
                                header: strings.level,
                                text: character.level.toString(),
                                width: boxWidth,
                                loading: false,
                              ),
                              CompanionInfoBox(
                                header: strings.playtime,
                                text:
                                    '${GuildWarsUtil.calculatePlayTime(character.age)}h',
                                width: boxWidth,
                                loading: false,
                              ),
                              CompanionInfoBox(
                                header: strings.deaths,
                                text: character.deaths.toString(),
                                width: boxWidth,
                                loading: false,
                              ),
                            ],
                          ),
                          IntrinsicHeight(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  width: boxWidth * 2 + gap,
                                  child: CharacterBirthdayCard(
                                    created: character.created,
                                  ),
                                ),
                                SizedBox(
                                  width: boxWidth,
                                  child: character.crafting.isNotEmpty
                                      ? CharacterCraftingCard(
                                          craftingList: character.crafting,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            BlocBuilder<CharacterBloc, CharacterState>(
              builder: (context, state) {
                if (state is ErrorCharactersState) {
                  return Expanded(
                    child: Center(
                      child: CompanionError(
                        title: 'the character',
                        localizedMessage: strings.errorLoadingCharacter,
                        onTryAgain: () => BlocProvider.of<CharacterBloc>(
                          context,
                        ).add(LoadCharactersEvent()),
                      ),
                    ),
                  );
                }

                if (state is LoadedCharactersState) {
                  return _CharacterButtons(
                    character: character,
                    itemsLoaded: state.itemsLoaded,
                    buildsLoaded: state.buildsLoaded,
                  );
                }

                return Expanded(
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterButtons extends StatelessWidget {
  final Character character;
  final bool itemsLoaded;
  final bool buildsLoaded;

  _CharacterButtons({
    required this.character,
    required this.itemsLoaded,
    required this.buildsLoaded,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, state) {
        if (state is AuthenticatedState) {
          return Expanded(
            child: RefreshIndicator(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              color: Theme.of(context).cardColor,
              onRefresh: () async {
                BlocProvider.of<CharacterBloc>(
                  context,
                ).add(LoadCharactersEvent());
                await Future.delayed(Duration(milliseconds: 200), () {});
              },
              child: CompanionListView(
                children: <Widget>[
                  if (state.tokenInfo.permissions.contains('inventories') &&
                      state.tokenInfo.permissions.contains('builds'))
                    CompanionButton(
                      color: Colors.teal,
                      onTap: () {
                        if (!itemsLoaded) {
                          BlocProvider.of<CharacterBloc>(
                            context,
                          ).add(LoadCharacterDetailsEvent());
                        }

                        if (character.equipmentTabs
                                .where((e) => e.equipment.length > 0)
                                .length ==
                            1) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => EquipmentPage(
                                character,
                                character.equipmentTabs
                                    .where((e) => e.equipment.length > 0)
                                    .first,
                                singular: true,
                              ),
                            ),
                          );

                          return;
                        }

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                EquipmentSelectionPage(character),
                          ),
                        );
                      },
                      title: strings.equipment,
                      leading: Icon(
                        GuildWarsIcons.equipment,
                        size: 48.0,
                        color: Colors.white,
                      ),
                    ),
                  if (state.tokenInfo.permissions.contains('builds'))
                    CompanionButton(
                      color: Colors.purple,
                      onTap: () {
                        if (!buildsLoaded) {
                          BlocProvider.of<CharacterBloc>(
                            context,
                          ).add(LoadCharacterDetailsEvent());
                        }

                        if (buildsLoaded &&
                            character.buildTabs.length == 1 &&
                            character.buildTabs.first.build != null) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CharacterBuildPage(
                                characterName: character.name,
                                tab: character.buildTabs.first.tab,
                                singular: true,
                              ),
                            ),
                          );

                          return;
                        }

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                CharacterBuildSelectionPage(character),
                          ),
                        );
                      },
                      title: strings.builds,
                      leading: FaIcon(
                        FontAwesomeIcons.hammer,
                        size: 35.0,
                        color: Colors.white,
                      ),
                    ),
                  if (state.tokenInfo.permissions.contains('inventories'))
                    CompanionButton(
                      color: Colors.indigo,
                      onTap: () {
                        if (!itemsLoaded) {
                          BlocProvider.of<CharacterBloc>(
                            context,
                          ).add(LoadCharacterDetailsEvent());
                        }

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => InventoryPage(character),
                          ),
                        );
                      },
                      title: strings.inventory,
                      leading: Icon(
                        GuildWarsIcons.inventory,
                        size: 48.0,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          );
        }

        return Container();
      },
    );
  }
}
