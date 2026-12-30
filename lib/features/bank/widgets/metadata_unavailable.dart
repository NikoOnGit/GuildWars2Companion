import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class BankMetadataUnavailable extends StatelessWidget {
  const BankMetadataUnavailable({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        Text(AppLocalizations.of(context)!.bankMetadataUnavailable),
        TextButton(
          onPressed: () => context.read<BankBloc>().add(LoadBankEvent()),
          child: Text(AppLocalizations.of(context)!.retryBank),
        ),
      ],
    ),
  );
}
