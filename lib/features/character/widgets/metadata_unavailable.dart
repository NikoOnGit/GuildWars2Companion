import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CharacterMetadataUnavailable extends StatelessWidget {
  const CharacterMetadataUnavailable({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(AppLocalizations.of(context)!.someItemDetailsUnavailable),
        ),
        TextButton(
          onPressed: () =>
              context.read<CharacterBloc>().add(RefreshCharacterDetailsEvent()),
          child: Text(AppLocalizations.of(context)!.retryCharacterDetails),
        ),
      ],
    ),
  );
}
