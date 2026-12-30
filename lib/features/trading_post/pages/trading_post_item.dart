import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/coin.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/info_row.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item/pages/item.dart';
import 'package:guildwars2_companion/features/trading_post/bloc/bloc.dart';
import 'package:guildwars2_companion/features/trading_post/models/listing_offer.dart';
import 'package:guildwars2_companion/features/trading_post/models/transaction.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class TradingPostItemPage extends StatelessWidget {
  final Item item;
  final int? orderValue;

  TradingPostItemPage({required this.item, this.orderValue});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? Colors.red
              : Theme.of(context).cardColor,
          elevation: 0.0,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(right: 4.0),
                child: Container(
                  width: 28,
                  height: 28,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4.0),
                    child: CompanionCachedImage(
                      imageUrl: item.icon,
                      color: Colors.white,
                      iconSize: 20,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(item.name, style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
          actions: <Widget>[
            IconButton(
              icon: FaIcon(FontAwesomeIcons.circleInfo, size: 20.0),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      ItemPage(item: item, section: ItemSection.TRADING_POST),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: <Widget>[
            Material(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.red
                  : Theme.of(context).cardColor,
              elevation: Theme.of(context).brightness == Brightness.light
                  ? 4.0
                  : 0.0,
              child: TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Color(0xFFE0E0E0),
                indicatorColor: Colors.white,
                tabs: [
                  Tab(
                    child: Text(
                      strings.buyers,
                      style: TextStyle(fontSize: 16.0),
                    ),
                  ),
                  Tab(
                    child: Text(
                      strings.sellers,
                      style: TextStyle(fontSize: 16.0),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<TradingPostBloc, TradingPostState>(
                builder: (context, state) {
                  if (state is ErrorTradingPostState) {
                    return Center(
                      child: CompanionError(
                        title: 'the listings',
                        localizedMessage: strings.errorLoadingListings,
                        onTryAgain: () => _reloadListings(context),
                      ),
                    );
                  }

                  if (state is LoadedTradingPostState) {
                    final tradingPostTransaction = _getTradingPostTransaction(
                      state,
                    );
                    final listing = tradingPostTransaction?.listing;

                    if (tradingPostTransaction == null) {
                      return Center(
                        child: CompanionError(
                          title: 'the listings',
                          localizedMessage: strings.errorLoadingListings,
                          onTryAgain: () => _reloadListings(context),
                        ),
                      );
                    }
                    if (state.hasError) {
                      return Center(
                        child: CompanionError(
                          title: 'the listings',
                          localizedMessage: strings.errorLoadingListings,
                          onTryAgain: () => BlocProvider.of<TradingPostBloc>(
                            context,
                          ).add(LoadTradingPostListingsEvent(itemId: item.id)),
                        ),
                      );
                    }
                    if (!tradingPostTransaction.loading && listing != null) {
                      return TabBarView(
                        children: <Widget>[
                          _ListingTab(
                            offers: listing.buys,
                            isBuy: true,
                            errorMessage: strings.noOrdersFound,
                            item: item,
                            orderValue: orderValue,
                          ),
                          _ListingTab(
                            offers: listing.sells,
                            isBuy: false,
                            errorMessage: strings.noItemsFound,
                            item: item,
                            orderValue: orderValue,
                          ),
                        ],
                      );
                    }
                  }

                  return Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  TradingPostTransaction? _getTradingPostTransaction(
    LoadedTradingPostState state,
  ) {
    return [
      ...state.buying,
      ...state.selling,
      ...state.bought,
      ...state.sold,
    ].where((transaction) => transaction.itemId == item.id).firstOrNull;
  }

  void _reloadListings(BuildContext context) {
    context.read<TradingPostBloc>()
      ..add(LoadTradingPostEvent())
      ..add(LoadTradingPostListingsEvent(itemId: item.id));
  }
}

class _ListingTab extends StatelessWidget {
  final List<ListingOffer> offers;
  final Item item;
  final int? orderValue;
  final bool isBuy;
  final String errorMessage;

  _ListingTab({
    required this.offers,
    required this.item,
    required this.orderValue,
    required this.isBuy,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    if (offers.isEmpty) {
      return RefreshIndicator(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        color: Theme.of(context).cardColor,
        onRefresh: () async {
          BlocProvider.of<TradingPostBloc>(
            context,
          ).add(LoadTradingPostListingsEvent(itemId: item.id));
          await Future.delayed(Duration(milliseconds: 200), () {});
        },
        child: ListView(
          children: <Widget>[
            Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  errorMessage,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      backgroundColor: Theme.of(context).colorScheme.secondary,
      color: Theme.of(context).cardColor,
      onRefresh: () async {
        BlocProvider.of<TradingPostBloc>(
          context,
        ).add(LoadTradingPostListingsEvent(itemId: item.id));
        await Future.delayed(Duration(milliseconds: 200), () {});
      },
      child: ListView(
        children: offers
            .map(
              (o) => Container(
                color: o.unitPrice == orderValue
                    ? (Theme.of(context).brightness == Brightness.light
                          ? Colors.red[100]
                          : Colors.white24)
                    : null,
                padding: EdgeInsets.symmetric(horizontal: 8.0),
                child: CompanionInfoRow(
                  header: isBuy
                      ? strings.quantityOrdered(
                          GuildWarsUtil.intToString(o.quantity),
                        )
                      : strings.quantityAvailable(
                          GuildWarsUtil.intToString(o.quantity),
                        ),
                  widget: CompanionCoin(o.unitPrice),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
