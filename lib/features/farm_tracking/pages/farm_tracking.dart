import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/coin.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/bank/widgets/bank_item_box.dart';
import 'package:guildwars2_companion/features/farm_tracking/bloc/farm_tracking_cubit.dart';
import 'package:guildwars2_companion/features/farm_tracking/models/farm_snapshot.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:guildwars2_companion/features/wallet/models/currency.dart';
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
      padding: clearBottomInset(
        context,
        const EdgeInsets.symmetric(vertical: 8),
      ),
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
          if (comparison.notCompared.isNotEmpty || !comparison.walletCompared)
            _message(
              strings.farmNotCompared(
                [
                  for (final source in comparison.notCompared)
                    _sourceName(source, strings),
                  if (!comparison.walletCompared) strings.wallet,
                ].join(', '),
              ),
            ),
          if (comparison.changes.isEmpty &&
              comparison.currencyChanges.isEmpty &&
              (comparison.compared.isNotEmpty || comparison.walletCompared))
            _message(strings.farmNoChanges),
          if (comparison.currencyChanges.isNotEmpty) ...[
            _heading(context, strings.farmCurrencies),
            for (final change in comparison.currencyChanges)
              _currencyRow(
                context,
                change,
                state.currencies[change.id],
                strings,
              ),
          ],
          if (comparison.changes.isNotEmpty) ...[
            _heading(context, strings.farmItems),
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
                  style: _amountStyle(context, change.amount),
                ),
              ),
          ],
        ],
      ],
    );
  }

  Widget _currencyRow(
    BuildContext context,
    FarmChange change,
    Currency? currency,
    AppLocalizations strings,
  ) {
    final sign = change.amount > 0 ? '+' : '-';
    final style = _amountStyle(context, change.amount);
    final coin = change.id == 1;
    return ListTile(
      leading: SizedBox.square(
        dimension: 32,
        child: currency == null || currency.icon.isEmpty
            ? const Icon(Icons.help_outline)
            : CompanionCachedImage(
                imageUrl: currency.icon,
                color: Colors.indigo,
                iconSize: 14,
                fit: BoxFit.contain,
              ),
      ),
      title: Text(
        currency == null || currency.name.isEmpty
            ? strings.farmUnknownCurrency(change.id)
            : currency.name,
      ),
      // Gold amounts are too wide to sit beside the name on narrow screens.
      subtitle: coin
          ? FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text('$sign ', style: style),
                  CompanionCoin(
                    change.amount.abs(),
                    includeZero: false,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ],
              ),
            )
          : null,
      trailing: coin
          ? null
          : Text(
              '$sign${GuildWarsUtil.intToString(change.amount.abs())}',
              style: style,
            ),
    );
  }

  TextStyle? _amountStyle(BuildContext context, int amount) => Theme.of(context)
      .textTheme
      .titleMedium
      ?.copyWith(color: amount > 0 ? Colors.green : Colors.red);

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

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
