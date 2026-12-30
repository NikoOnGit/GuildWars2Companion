import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/bank/widgets/bank_item_box.dart';
import 'package:guildwars2_companion/features/farm_tracking/bloc/farm_tracking_cubit.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class FarmTrackingPage extends StatelessWidget {
  const FarmTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final account = context.read<AccountBloc>().state;
    final permissions = account is AuthenticatedState
        ? account.tokenInfo.permissions
        : const <String>[];

    return CompanionAccent(
      lightColor: Colors.indigo,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: strings.farmTracking,
          color: Colors.indigo,
        ),
        body: BlocBuilder<FarmTrackingCubit, FarmTrackingState>(
          builder: (context, state) =>
              _body(context, state, permissions, strings),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    FarmTrackingState state,
    List<String> permissions,
    AppLocalizations strings,
  ) {
    if (!permissions.contains('inventories')) {
      return Center(child: _message(strings.farmNoPermission));
    }

    final cubit = context.read<FarmTrackingCubit>();
    final localizations = MaterialLocalizations.of(context);
    String time(DateTime value) =>
        '${localizations.formatShortDate(value)} '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value))}';
    final start = state.start;
    final end = state.end;
    final comparison = state.comparison;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _message(strings.farmIntro),
        if (start != null) _message(strings.farmStartedAt(time(start.takenAt))),
        if (end != null) _message(strings.farmComparedAt(time(end.takenAt))),
        if (state.failed) _message(strings.farmReadFailed),
        if (state.busy) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: state.busy
                    ? null
                    : () => cubit.takeSnapshot(permissions),
                child: Text(
                  start == null ? strings.farmStart : strings.farmCompare,
                ),
              ),
              if (start != null)
                OutlinedButton(
                  onPressed: state.busy
                      ? null
                      : () => _confirmReset(context, cubit, strings),
                  child: Text(strings.farmNewSession),
                ),
            ],
          ),
        ),
        if (comparison != null) ...[
          if (comparison.notCompared.isNotEmpty)
            _message(
              strings.farmNotCompared(
                comparison.notCompared
                    .map((source) => _sourceName(source, strings))
                    .join(', '),
              ),
            ),
          if (comparison.compared.isNotEmpty) ...[
            if (comparison.changes.isEmpty) _message(strings.farmNoChanges),
            for (final change in comparison.changes)
              ListTile(
                leading: BankItemBox(
                  id: change.id,
                  quantity: change.amount.abs(),
                  item: state.items[change.id],
                  hero: 'farm ${change.id}',
                  section: ItemSection.ALL,
                ),
                title: Text(
                  state.items[change.id]?.name ??
                      strings.unknownItem(change.id),
                ),
                trailing: Text(
                  change.amount > 0 ? '+${change.amount}' : '${change.amount}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: change.amount > 0 ? Colors.green : Colors.red,
                  ),
                ),
              ),
          ],
        ],
      ],
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    FarmTrackingCubit cubit,
    AppLocalizations strings,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(strings.farmDiscardConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.farmNewSession),
          ),
        ],
      ),
    );
    if (confirmed == true) cubit.reset();
  }

  String _sourceName(SearchSource source, AppLocalizations strings) =>
      switch (source) {
        SearchSource.bank => strings.bank,
        SearchSource.sharedInventory => strings.sharedInventory,
        SearchSource.materials => strings.materials,
        SearchSource.characters => strings.characters,
      };

  Widget _message(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Text(text, textAlign: TextAlign.center),
  );
}
