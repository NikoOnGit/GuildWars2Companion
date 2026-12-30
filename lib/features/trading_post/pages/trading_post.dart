import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/coin.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/trading_post/bloc/bloc.dart';
import 'package:guildwars2_companion/features/trading_post/models/transaction.dart';
import 'package:guildwars2_companion/features/trading_post/models/trading_post_data.dart';
import 'package:guildwars2_companion/features/trading_post/pages/trading_post_item.dart';
import 'package:guildwars2_companion/features/trading_post/widgets/delivery.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class TradingPostPage extends StatefulWidget {
  @override
  _TradingPostPageState createState() => _TradingPostPageState();
}

class _TradingPostPageState extends State<TradingPostPage> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.green,
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: CompanionAppBar(
            title: strings.tradingPost,
            color: Colors.green,
            elevation: 0.0,
          ),
          body: Column(
            children: <Widget>[
              Material(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.green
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
                        strings.buying,
                        style: TextStyle(fontSize: 14.0),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Tab(
                      child: Text(
                        strings.selling,
                        style: TextStyle(fontSize: 14.0),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Tab(
                      child: Text(
                        strings.bought,
                        style: TextStyle(fontSize: 14.0),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Tab(
                      child: Text(
                        strings.sold,
                        style: TextStyle(fontSize: 14.0),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                          title: 'the trading post',
                          localizedMessage: strings.errorLoadingTradingPost,
                          onTryAgain: () => BlocProvider.of<TradingPostBloc>(
                            context,
                          ).add(LoadTradingPostEvent()),
                        ),
                      );
                    }

                    if (state is LoadedTradingPostState) {
                      return Stack(
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                              bottom:
                                  TradingPostExpandableDelivery.collapsedHeight(
                                    context,
                                  ),
                            ),
                            child: TabBarView(
                              children: [
                                _TransactionTab(
                                  transactions: state.buying,
                                  unavailable: state.unavailableSections
                                      .contains(TradingPostSection.buying),
                                  metadataIncomplete: state.metadataIncomplete,
                                ),
                                _TransactionTab(
                                  transactions: state.selling,
                                  unavailable: state.unavailableSections
                                      .contains(TradingPostSection.selling),
                                  metadataIncomplete: state.metadataIncomplete,
                                ),
                                _TransactionTab(
                                  transactions: state.bought,
                                  unavailable: state.unavailableSections
                                      .contains(TradingPostSection.bought),
                                  metadataIncomplete: state.metadataIncomplete,
                                ),
                                _TransactionTab(
                                  transactions: state.sold,
                                  unavailable: state.unavailableSections
                                      .contains(TradingPostSection.sold),
                                  metadataIncomplete: state.metadataIncomplete,
                                ),
                              ],
                            ),
                          ),
                          _DeliveryBackground(
                            display:
                                _expanded && state.tradingPostDelivery != null,
                            onTap: () => _toggleExpanded(),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: state.tradingPostDelivery == null
                                ? SizedBox(
                                    height:
                                        TradingPostExpandableDelivery.collapsedHeight(
                                          context,
                                        ),
                                    child: _RetryNotice(
                                      message: strings.deliveryUnavailable,
                                    ),
                                  )
                                : TradingPostExpandableDelivery(
                                    tradingPostDelivery:
                                        state.tradingPostDelivery!,
                                    expanded: _expanded,
                                    onExpand: () => _toggleExpanded(),
                                  ),
                          ),
                        ],
                      );
                    }

                    return Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleExpanded() {
    setState(() {
      _expanded = !_expanded;
    });
  }
}

class _TransactionTab extends StatelessWidget {
  final List<TradingPostTransaction> transactions;
  final bool unavailable;
  final bool metadataIncomplete;

  _TransactionTab({
    required this.transactions,
    required this.unavailable,
    required this.metadataIncomplete,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    if (unavailable) {
      return Center(
        child: _RetryNotice(message: strings.transactionsUnavailable),
      );
    }
    if (transactions.isEmpty && !metadataIncomplete) {
      return RefreshIndicator(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? Colors.green
            : Colors.white,
        color: Theme.of(context).cardColor,
        onRefresh: () async {
          BlocProvider.of<TradingPostBloc>(context).add(LoadTradingPostEvent());
          await Future.delayed(Duration(milliseconds: 200), () {});
        },
        child: ListView(
          children: <Widget>[
            Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  strings.noItemsFound,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? Colors.green
          : Colors.white,
      color: Theme.of(context).cardColor,
      onRefresh: () async {
        BlocProvider.of<TradingPostBloc>(context).add(LoadTradingPostEvent());
        await Future.delayed(Duration(milliseconds: 200), () {});
      },
      child: CompanionListView(
        children: [
          if (metadataIncomplete)
            _RetryNotice(message: strings.someItemDetailsUnavailable),
          if (transactions.isEmpty) Center(child: Text(strings.noItemsFound)),
          ...transactions
              .map(
                (t) => CompanionButton(
                  leading: Stack(
                    alignment: Alignment.topRight,
                    children: <Widget>[
                      CompanionCachedImage(
                        height: 64.0,
                        imageUrl: t.itemInfo?.icon,
                        color: Colors.black,
                        iconSize: 28,
                        fit: BoxFit.fill,
                      ),
                      if (t.quantity > 1)
                        Padding(
                          padding: EdgeInsets.only(right: 2.0),
                          child: Text(
                            t.quantity.toString(),
                            style: TextStyle(
                              color: Color(0xFFe3e0b5),
                              fontSize: 18.0,
                              shadows: [
                                BoxShadow(color: Colors.black, blurRadius: 6.0),
                                BoxShadow(color: Colors.black, blurRadius: 2.0),
                                BoxShadow(color: Colors.black, blurRadius: 4.0),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitleWidgets: <Widget>[CompanionCoin(t.price)],
                  height: math.max(
                    80.0,
                    MediaQuery.textScalerOf(context).scale(80.0),
                  ),
                  title: t.itemInfo?.name ?? strings.itemUnavailable(t.itemId),
                  color: Colors.white,
                  foregroundColor: Colors.black,
                  onTap: t.itemInfo == null
                      ? null
                      : () {
                          if (!t.loading && t.listing == null) {
                            BlocProvider.of<TradingPostBloc>(context).add(
                              LoadTradingPostListingsEvent(itemId: t.itemId),
                            );
                          }

                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => TradingPostItemPage(
                                item: t.itemInfo!,
                                orderValue: null,
                              ),
                            ),
                          );
                        },
                ),
              )
              .toList(),
        ],
      ),
    );
  }
}

class _RetryNotice extends StatelessWidget {
  final String message;

  const _RetryNotice({required this.message});

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: Text(message)),
        TextButton(
          onPressed: () =>
              context.read<TradingPostBloc>().add(LoadTradingPostEvent()),
          child: Text(AppLocalizations.of(context)!.retry),
        ),
      ],
    ),
  );
}

class _DeliveryBackground extends StatelessWidget {
  final bool display;
  final VoidCallback onTap;

  _DeliveryBackground({required this.display, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !display,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 350),
          height: double.infinity,
          width: double.infinity,
          color: display ? Colors.black38 : Colors.transparent,
        ),
      ),
    );
  }
}
