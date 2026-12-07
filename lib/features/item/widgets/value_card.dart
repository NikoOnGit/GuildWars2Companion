import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/coin.dart';
import 'package:guildwars2_companion/core/widgets/info_card.dart';
import 'package:guildwars2_companion/core/widgets/info_row.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/trading_post/models/price.dart';
import 'package:guildwars2_companion/features/trading_post/repositories/trading_post.dart';

class ItemValueCard extends StatelessWidget {
  final Item item;

  ItemValueCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TradingPostPrice>(
      future: RepositoryProvider.of<TradingPostRepository>(
        context,
      ).getItemPrice(item.id),
      builder: (context, snapshot) {
        final buyPrice = snapshot.data?.buys?.unitPrice;
        final sellPrice = snapshot.data?.sells?.unitPrice;
        return CompanionInfoCard(
          title: 'Value',
          child: Column(
            children: [
              CompanionInfoRow(
                header: 'Vendor',
                widget: CompanionCoin(item.vendorValue),
              ),
              CompanionInfoRow(
                header: 'Trading Post Buy',
                text:
                    snapshot.hasError || (snapshot.hasData && buyPrice == null)
                    ? '-'
                    : null,
                widget: snapshot.hasError
                    ? null
                    : buyPrice != null
                    ? CompanionCoin(buyPrice)
                    : snapshot.hasData
                    ? null
                    : _LoadingValue(),
              ),
              CompanionInfoRow(
                header: 'Trading Post Sell',
                text:
                    snapshot.hasError || (snapshot.hasData && sellPrice == null)
                    ? '-'
                    : null,
                widget: snapshot.hasError
                    ? null
                    : sellPrice != null
                    ? CompanionCoin(sellPrice)
                    : snapshot.hasData
                    ? null
                    : _LoadingValue(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LoadingValue extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16.0,
      height: 16.0,
      child: CircularProgressIndicator(strokeWidth: 2.0),
    );
  }
}
