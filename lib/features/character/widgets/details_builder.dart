import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';

class CharacterDetailsBuilder extends StatelessWidget {
  final String characterName;
  final Widget Function(BuildContext, Character) builder;

  const CharacterDetailsBuilder({
    super.key,
    required this.characterName,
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
            if (state.detailsError) {
              return _error(context, LoadCharacterDetailsEvent());
            }
            if (state.detailsLoaded) {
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
      onTryAgain: () => context.read<CharacterBloc>().add(retry),
    ),
  );
}
