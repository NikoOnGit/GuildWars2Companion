import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';

class BankMetadataUnavailable extends StatelessWidget {
  const BankMetadataUnavailable({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        const Text('Some bank item or category details are unavailable.'),
        TextButton(
          onPressed: () => context.read<BankBloc>().add(LoadBankEvent()),
          child: const Text('Retry loading bank'),
        ),
      ],
    ),
  );
}
