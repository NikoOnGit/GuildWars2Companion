import 'package:guildwars2_companion/features/trading_post/models/delivery.dart';
import 'package:guildwars2_companion/features/trading_post/models/transaction.dart';

class TradingPostData {
  final List<TradingPostTransaction> buying;
  final List<TradingPostTransaction> selling;
  final List<TradingPostTransaction> bought;
  final List<TradingPostTransaction> sold;
  final TradingPostDelivery tradingPostDelivery;

  TradingPostData({
    required this.buying,
    required this.selling,
    required this.bought,
    required this.sold,
    required this.tradingPostDelivery,
  });
}
