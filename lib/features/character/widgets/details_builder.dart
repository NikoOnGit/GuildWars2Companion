import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CharacterDetailsBuilder extends StatelessWidget {
  final String characterName;
  final CharacterDetailsSection section;
  final Widget Function(BuildContext, Character) builder;

  const CharacterDetailsBuilder({
    super.key,
    required this.characterName,
    required this.section,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CharacterBloc, CharacterState>(
        builder: (context, state) {
          if (state is ErrorCharactersState) {
            return _error(context, RefreshCharacterDetailsEvent());
          }
          if (state is LoadedCharactersState) {
            final sectionError = section == CharacterDetailsSection.items
                ? state.itemsError
                : state.buildsError;
            final sectionLoaded = section == CharacterDetailsSection.items
                ? state.itemsLoaded
                : state.buildsLoaded;
            if (sectionError) {
              return _error(context, LoadCharacterDetailsEvent());
            }
            if (sectionLoaded) {
              final character = state.characters
                  .where((character) => character.name == characterName)
                  .firstOrNull;
              return character == null
                  ? _error(context, RefreshCharacterDetailsEvent())
                  : builder(context, character);
            }
          }
          return Center(child: CircularProgressIndicator());
        },
      );

  Widget _error(BuildContext context, CharacterEvent retry) => Center(
    child: CompanionError(
      title: 'the character details',
      localizedMessage: AppLocalizations.of(
        context,
      )!.errorLoadingCharacterDetails,
      onTryAgain: () => context.read<CharacterBloc>().add(retry),
    ),
  );
}
