import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/character/pages/build.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/widgets/details_builder.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CharacterBuildSelectionPage extends StatelessWidget {
  final Character _character;

  CharacterBuildSelectionPage(this._character);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.purple,
      child: Scaffold(
        appBar: CompanionAppBar(title: strings.builds, color: Colors.purple),
        body: CharacterDetailsBuilder(
          characterName: _character.name,
          section: CharacterDetailsSection.builds,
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
                children: character.buildTabs
                    .map(
                      (b) => b.build == null
                          ? ListTile(
                              title: Text(
                                strings.numberedBuildUnavailable(b.tab),
                              ),
                            )
                          : CompanionButton(
                              color: character.professionColor,
                              title: b.build!.name.isNotEmpty
                                  ? b.build!.name
                                  : strings.unnamedBuild,
                              height: b.isActive && b.build!.metadataIncomplete
                                  ? 112
                                  : 80,
                              subtitleWidgets: [
                                if (b.isActive)
                                  Text(
                                    strings.active,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                if (b.build!.metadataIncomplete)
                                  Text(
                                    strings.someDetailsUnavailable,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                              leading: ColorFiltered(
                                child: CompanionCachedImage(
                                  imageUrl: character.professionInfo?.iconBig,
                                  height: 48,
                                  color: Colors.white,
                                  iconSize: 28,
                                  fit: BoxFit.cover,
                                ),
                                colorFilter: ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcATop,
                                ),
                              ),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => CharacterBuildPage(
                                    characterName: character.name,
                                    tab: b.tab,
                                  ),
                                ),
                              ),
                            ),
                    )
                    .toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}
