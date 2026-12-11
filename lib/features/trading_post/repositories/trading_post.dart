import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/trading_post/models/delivery.dart';
import 'package:guildwars2_companion/features/trading_post/models/listing.dart';
import 'package:guildwars2_companion/features/trading_post/models/price.dart';
import 'package:guildwars2_companion/features/trading_post/models/trading_post_data.dart';
import 'package:guildwars2_companion/features/trading_post/models/transaction.dart';
import 'package:guildwars2_companion/features/trading_post/services/trading_post.dart';

class TradingPostRepository {
  final TradingPostService tradingPostService;
  final ItemService itemService;

  TradingPostRepository({
    required this.tradingPostService,
    required this.itemService,
  });

  Future<TradingPostData> getTradingPostData() async {
    final networkResults = await Future.wait<Object?>([
      _loadSection(
        'buying',
        () => tradingPostService.getTransactions('current', 'buys'),
      ),
      _loadSection(
        'selling',
        () => tradingPostService.getTransactions('current', 'sells'),
      ),
      _loadSection(
        'bought',
        () => tradingPostService.getTransactions('history', 'buys'),
      ),
      _loadSection(
        'sold',
        () => tradingPostService.getTransactions('history', 'sells'),
      ),
      _loadSection('delivery', tradingPostService.getDelivery),
    ]);

    final buying = networkResults[0] as List<TradingPostTransaction>?;
    final selling = networkResults[1] as List<TradingPostTransaction>?;
    final bought = networkResults[2] as List<TradingPostTransaction>?;
    final sold = networkResults[3] as List<TradingPostTransaction>?;
    final delivery = networkResults[4] as TradingPostDelivery?;
    final unavailable = <TradingPostSection>{
      if (buying == null) TradingPostSection.buying,
      if (selling == null) TradingPostSection.selling,
      if (bought == null) TradingPostSection.bought,
      if (sold == null) TradingPostSection.sold,
      if (delivery == null) TradingPostSection.delivery,
    };

    final transactions = [...?buying, ...?selling, ...?bought, ...?sold];
    final itemIds = <int>{
      ...transactions.map((t) => t.itemId),
      ...?delivery?.items.map((item) => item.id),
    };

    var metadataIncomplete = false;
    final items = await itemService.getAvailableItems(
      itemIds.toList(),
      onFailure: (error, stackTrace) {
        metadataIncomplete = true;
        debugPrint(
          'Trading post item metadata unavailable: ${error.runtimeType}',
        );
      },
    );
    final itemsById = {for (final item in items) item.id: item};
    if (itemIds.any((id) => !itemsById.containsKey(id))) {
      metadataIncomplete = true;
      debugPrint('Some trading post item metadata was not returned');
    }

    for (final transaction in transactions) {
      transaction.itemInfo = itemsById[transaction.itemId];
    }
    for (final item in delivery?.items ?? <DeliveryItem>[]) {
      item.itemInfo = itemsById[item.id];
    }

    return TradingPostData(
      bought: bought ?? [],
      buying: buying ?? [],
      selling: selling ?? [],
      sold: sold ?? [],
      tradingPostDelivery: delivery,
      unavailableSections: unavailable,
      metadataIncomplete: metadataIncomplete,
    );
  }

  Future<T?> _loadSection<T>(String name, Future<T> Function() load) async {
    try {
      return await load();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown)
        rethrow;
      debugPrint('Trading post $name unavailable: ${error.type.name}');
    } on TypeError catch (error) {
      debugPrint('Invalid trading post $name response: $error');
    } on FormatException catch (error) {
      debugPrint('Invalid trading post $name response: ${error.message}');
    }
    return null;
  }

  Future<void> loadTradingPostListings(
    TradingPostTransaction transaction,
  ) async {
    TradingPostListing listing = await tradingPostService.getListing(
      transaction.itemId,
    );

    transaction.listing = listing;
    transaction.loading = false;

    return;
  }

  Future<TradingPostPrice> getItemPrice(int itemId) {
    return tradingPostService.getItemPrice(itemId);
  }
}
