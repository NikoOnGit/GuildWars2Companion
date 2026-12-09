import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/coin.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/wallet/bloc/bloc.dart';
import 'package:guildwars2_companion/features/wallet/models/currency.dart';

class WalletPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.orange,
      child: Scaffold(
        appBar: CompanionAppBar(title: 'Wallet', color: Colors.orange),
        body: BlocBuilder<WalletBloc, WalletState>(
          builder: (context, state) {
            if (state is ErrorWalletState) {
              return Center(
                child: CompanionError(
                  title: 'the wallet',
                  onTryAgain: () => BlocProvider.of<WalletBloc>(
                    context,
                  ).add(LoadWalletEvent()),
                ),
              );
            }

            if (state is LoadedWalletState) {
              return RefreshIndicator(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                color: Theme.of(context).cardColor,
                onRefresh: () async {
                  BlocProvider.of<WalletBloc>(context).add(LoadWalletEvent());
                  await Future.delayed(Duration(milliseconds: 200), () {});
                },
                child: CompanionListView(
                  children: [
                    if (state.metadataIncomplete)
                      Card(
                        child: Column(
                          children: [
                            const Text(
                              'Some currency details are unavailable.',
                            ),
                            TextButton(
                              onPressed: () => context.read<WalletBloc>().add(
                                LoadWalletEvent(),
                              ),
                              child: const Text('Retry loading wallet'),
                            ),
                          ],
                        ),
                      ),
                    ...List.generate(
                      state.currencies.length,
                      (index) => _CurrencyRow(
                        currency: state.currencies[index],
                        highlight: index % 2 == 1,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  final Currency currency;
  final bool highlight;

  _CurrencyRow({required this.currency, required this.highlight});

  @override
  Widget build(BuildContext context) {
    final value = currency.value;
    return Container(
      padding: EdgeInsets.all(8.0),
      color: highlight
          ? (Theme.of(context).brightness == Brightness.light
                ? Colors.black12
                : Colors.white12)
          : null,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              !currency.metadataAvailable
                  ? 'Currency ${currency.id} (metadata unavailable)'
                  : currency.name.isEmpty
                  ? 'Currency ${currency.id} (name unavailable)'
                  : currency.name,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          if (value == null)
            const Text('Unavailable')
          else if (currency.name == 'Coin' || currency.id == 1)
            Padding(
              padding: EdgeInsets.only(right: 2.0),
              child: CompanionCoin(
                value,
                innerPadding: 6.0,
                color:
                    Theme.of(context).textTheme.bodyLarge?.color ??
                    Theme.of(context).colorScheme.onSurface,
              ),
            )
          else
            Padding(
              padding: EdgeInsets.only(left: 8.0),
              child: Row(
                children: <Widget>[
                  Text(
                    GuildWarsUtil.intToString(value),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Container(
                    width: 20.0,
                    height: 20.0,
                    margin: EdgeInsets.only(left: 8.0),
                    child: currency.icon.isEmpty
                        ? const Tooltip(
                            message: 'Currency icon unavailable',
                            child: Icon(Icons.help_outline, size: 20.0),
                          )
                        : CompanionCachedImage(
                            imageUrl: currency.icon,
                            color: Colors.orange,
                            iconSize: 14,
                            fit: BoxFit.cover,
                          ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
