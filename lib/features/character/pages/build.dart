import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/build/pages/build.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/widgets/details_builder.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CharacterBuildPage extends StatelessWidget {
  final String characterName;
  final int tab;
  final bool singular;

  const CharacterBuildPage({
    super.key,
    required this.characterName,
    required this.tab,
    this.singular = false,
  });

  @override
  Widget build(BuildContext context) => CharacterDetailsBuilder(
    characterName: characterName,
    section: CharacterDetailsSection.builds,
    builder: (context, character) {
      final build = character.buildTabs
          .where((entry) => entry.tab == tab)
          .firstOrNull
          ?.build;
      if (build == null) {
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.buildUnavailable),
          ),
          body: Center(
            child: CompanionError(
              title: 'the build',
              localizedMessage: AppLocalizations.of(context)!.errorLoadingBuild,
              onTryAgain: () => context.read<CharacterBloc>().add(
                RefreshCharacterDetailsEvent(),
              ),
            ),
          ),
        );
      }
      return BuildPage(
        build,
        singular: singular,
        onRetryMetadata: () =>
            context.read<CharacterBloc>().add(RefreshCharacterDetailsEvent()),
      );
    },
  );
}
