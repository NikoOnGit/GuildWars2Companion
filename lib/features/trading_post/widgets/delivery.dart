import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/coin.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';
import 'package:guildwars2_companion/features/trading_post/models/delivery.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class TradingPostExpandableDelivery extends StatefulWidget {
  final TradingPostDelivery tradingPostDelivery;
  final bool expanded;
  final VoidCallback onExpand;

  TradingPostExpandableDelivery({
    required this.tradingPostDelivery,
    required this.expanded,
    required this.onExpand,
  });

  static double collapsedHeight(BuildContext context) =>
      math.max(64.0, MediaQuery.textScalerOf(context).scale(64.0));

  @override
  _TradingPostExpandableDeliveryState createState() =>
      _TradingPostExpandableDeliveryState();
}

class _TradingPostExpandableDeliveryState
    extends State<TradingPostExpandableDelivery>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    super.initState();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(TradingPostExpandableDelivery oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.expanded != oldWidget.expanded) {
      setState(() {
        _rotationController.animateTo(widget.expanded ? 1.0 : 0.0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return AnimatedContainer(
      key: ValueKey(MediaQuery.textScalerOf(context)),
      curve: Curves.ease,
      duration: Duration(milliseconds: 350),
      width: double.infinity,
      height: widget.expanded
          ? 336.0 + TradingPostExpandableDelivery.collapsedHeight(context)
          : TradingPostExpandableDelivery.collapsedHeight(context),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          if (Theme.of(context).brightness == Brightness.light)
            BoxShadow(color: Colors.grey, blurRadius: 5.0),
        ],
        border: Theme.of(context).brightness == Brightness.dark
            ? Border(top: BorderSide(color: Colors.white, width: 1.0))
            : null,
      ),
      child: Column(
        children: <Widget>[
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onExpand,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: <Widget>[
                    FaIcon(FontAwesomeIcons.inbox),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            RichText(
                              text: TextSpan(
                                text: strings.deliveryItems,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w500),
                                children: [
                                  TextSpan(
                                    text: GuildWarsUtil.intToString(
                                      widget.tradingPostDelivery.items.length,
                                    ),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: <Widget>[
                                Text(
                                  strings.deliveryFunds,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(fontWeight: FontWeight.w500),
                                ),
                                CompanionCoin(widget.tradingPostDelivery.coins),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    RotationTransition(
                      turns: Tween(
                        begin: 0.0,
                        end: -0.5,
                      ).animate(_rotationController),
                      child: FaIcon(FontAwesomeIcons.chevronUp, size: 18.0),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.expanded)
            Builder(
              builder: (context) {
                if (widget.tradingPostDelivery.items.isEmpty) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        strings.noItemsFound,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                    ),
                  );
                }
                return Expanded(
                  child: ListView(
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 4.0,
                          runSpacing: 4.0,
                          children: widget.tradingPostDelivery.items
                              .where((i) => i.id != -1)
                              .map(
                                (i) => i.itemInfo == null
                                    ? SizedBox(
                                        width: 100,
                                        child: Text(
                                          strings.deliveryItemUnavailable(
                                            i.id,
                                            i.count,
                                          ),
                                        ),
                                      )
                                    : ItemBox(
                                        item: i.itemInfo,
                                        hero:
                                            '${i.id} ${widget.tradingPostDelivery.items.indexOf(i)}',
                                        quantity: i.count,
                                        includeMargin: false,
                                        section: ItemSection.TRADING_POST,
                                      ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
