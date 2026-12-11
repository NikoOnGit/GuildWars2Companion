import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';

class CharacterMetadataUnavailable extends StatelessWidget {
  const CharacterMetadataUnavailable({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text('Some item details are unavailable.'),
        ),
        TextButton(
          onPressed: () =>
              context.read<CharacterBloc>().add(RefreshCharacterDetailsEvent()),
          child: const Text('Retry character details'),
        ),
      ],
    ),
  );
}
