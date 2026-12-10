import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/pvp/bloc/pvp_bloc.dart';

class PvpSeasonUnavailable extends StatelessWidget {
  const PvpSeasonUnavailable({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        const Text('Some PvP season details are unavailable.'),
        TextButton(
          onPressed: () => context.read<PvpBloc>().add(LoadPvpEvent()),
          child: const Text('Retry loading PvP'),
        ),
      ],
    ),
  );
}
