import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/pages/character.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CharactersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.blue,
      child: Scaffold(
        appBar: CompanionAppBar(title: strings.characters, color: Colors.blue),
        body: BlocBuilder<CharacterBloc, CharacterState>(
          builder: (context, state) {
            if (state is ErrorCharactersState) {
              return Center(
                child: CompanionError(
                  title: 'the characters',
                  localizedMessage: strings.errorLoadingCharacters,
                  onTryAgain: () => BlocProvider.of<CharacterBloc>(
                    context,
                  ).add(LoadCharactersEvent()),
                ),
              );
            }

            if (state is LoadedCharactersState) {
              return RefreshIndicator(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                color: Theme.of(context).cardColor,
                onRefresh: () async {
                  BlocProvider.of<CharacterBloc>(
                    context,
                  ).add(LoadCharactersEvent());
                  await Future.delayed(Duration(milliseconds: 200), () {});
                },
                child: CompanionListView(
                  children: [
                    if (state.characters.any(
                      (c) =>
                          c.titleDetailsIncomplete ||
                          c.professionDetailsIncomplete,
                    ))
                      Card(
                        child: Column(
                          children: [
                            Text(strings.characterMetadataUnavailable),
                            TextButton(
                              onPressed: () => context
                                  .read<CharacterBloc>()
                                  .add(LoadCharactersEvent()),
                              child: Text(strings.retryCharacterDetails),
                            ),
                          ],
                        ),
                      ),
                    ...state.characters.map(
                      (c) => _CharacterButton(character: c),
                    ),
                  ],
                ),
              );
            }

            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

class _CharacterButton extends StatelessWidget {
  final Character character;

  _CharacterButton({required this.character});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionButton(
      color: character.professionColor,
      title: character.name,
      leading: Hero(
        child: ColorFiltered(
          child: CompanionCachedImage(
            imageUrl: character.professionInfo?.iconBig,
            color: Colors.white,
            iconSize: 28,
            fit: BoxFit.cover,
          ),
          colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcATop),
        ),
        tag: character.name,
      ),
      subtitleWidgets: [
        Text(
          strings.characterSummary(
            character.level,
            character.race,
            character.professionInfo?.name ?? character.profession,
          ),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          strings.characterPlaytime(
            GuildWarsUtil.calculatePlayTime(character.age),
          ),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => CharacterPage(character))),
    );
  }
}
