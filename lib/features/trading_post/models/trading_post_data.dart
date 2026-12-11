import 'package:guildwars2_companion/features/trading_post/models/delivery.dart';
import 'package:guildwars2_companion/features/trading_post/models/transaction.dart';

enum TradingPostSection { buying, selling, bought, sold, delivery }

class TradingPostData {
  final List<TradingPostTransaction> buying;
  final List<TradingPostTransaction> selling;
  final List<TradingPostTransaction> bought;
  final List<TradingPostTransaction> sold;
  final TradingPostDelivery? tradingPostDelivery;
  final Set<TradingPostSection> unavailableSections;
  final bool metadataIncomplete;

  TradingPostData({
    required this.buying,
    required this.selling,
    required this.bought,
    required this.sold,
    required this.tradingPostDelivery,
    this.unavailableSections = const {},
    this.metadataIncomplete = false,
  });
}
