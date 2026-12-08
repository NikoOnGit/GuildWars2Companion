import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/trading_post/bloc/bloc.dart';
import 'package:guildwars2_companion/features/trading_post/models/delivery.dart';
import 'package:guildwars2_companion/features/trading_post/models/listing.dart';
import 'package:guildwars2_companion/features/trading_post/models/price.dart';
import 'package:guildwars2_companion/features/trading_post/models/transaction.dart';
import 'package:guildwars2_companion/features/trading_post/pages/trading_post.dart';
import 'package:guildwars2_companion/features/trading_post/repositories/trading_post.dart';
import 'package:guildwars2_companion/features/trading_post/services/trading_post.dart';
import 'package:material_ui/material_ui.dart';

TradingPostTransaction transaction(int id, int itemId) =>
    TradingPostTransaction.fromJson({
      'id': id,
      'item_id': itemId,
      'price': 100,
      'quantity': 2,
      'created': '2020-01-01T00:00:00Z',
    });

class _TradingService extends TradingPostService {
  _TradingService(Dio dio) : super(dio: dio);
  bool failListing = false;

  @override
  Future<List<TradingPostTransaction>> getTransactions(
    String time,
    String type,
  ) async => time == 'current' ? [transaction(type == 'buys' ? 1 : 2, 42)] : [];

  @override
  Future<TradingPostDelivery> getDelivery() async =>
      TradingPostDelivery(coins: 99, items: [DeliveryItem(id: 42, count: 3)]);

  @override
  Future<TradingPostListing> getListing(int itemId) async {
    if (failListing) throw StateError('listing failed');
    return TradingPostListing(id: itemId, buys: [], sells: []);
  }
}

class _ItemService extends ItemService {
  _ItemService(Dio dio) : super(dio: dio);
  bool missing = false;
  String? itemName;
  List<int> requested = [];

  @override
  Future<List<Item>> getItems(List<int> ids) async {
    requested = ids;
    return missing
        ? []
        : ids
              .map(
                (id) => Item.fromJson({
                  'id': id,
                  'name': itemName ?? 'Item $id',
                  'type': 'Consumable',
                  'level': 0,
                  'rarity': 'Basic',
                  'vendor_value': 1,
                }),
              )
              .toList();
  }
}

void main() {
  test('current transactions and price offers retain optional fields', () {
    final current = transaction(1, 42);
    expect(current.purchased, isNull);
    expect(TradingPostTransaction.fromJson(current.toJson()).purchased, isNull);
    final price = TradingPostPrice.fromJson({
      'id': 42,
      'whitelisted': false,
      'buys': {'quantity': 10, 'unit_price': 20},
      'sells': null,
    });
    expect(price.buys!.listings, isNull);
    expect(price.buys!.unitPrice, 20);
    expect(TradingPostPrice.fromJson(price.toJson()).sells, isNull);
  });

  test(
    'repository resolves item references and rejects missing items',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final items = _ItemService(dio);
      final repository = TradingPostRepository(
        tradingPostService: _TradingService(dio),
        itemService: items,
      );

      final data = await repository.getTradingPostData();
      expect(items.requested, [42]);
      expect(data.buying.single.itemInfo!.id, 42);
      expect(data.tradingPostDelivery.items.single.itemInfo!.id, 42);
      items.missing = true;
      await expectLater(repository.getTradingPostData(), throwsStateError);
    },
  );

  testWidgets('long transaction names fit and selected tabs remain readable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio();
    addTearDown(dio.close);
    final items = _ItemService(dio)
      ..itemName = 'Mighty Magician Mantle of the Lich';
    final bloc = TradingPostBloc(
      tradingPostRepository: TradingPostRepository(
        tradingPostService: _TradingService(dio),
        itemService: items,
      ),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.where((s) => s is LoadedTradingPostState).first;
    bloc.add(LoadTradingPostEvent());
    await loaded;

    for (final scale in [1.0, 1.5]) {
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: TradingPostPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Mighty Magician Mantle of the Lich'), findsOneWidget);
      final tabs = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabs.labelColor, Colors.white);
      expect(tabs.unselectedLabelColor, const Color(0xFFE0E0E0));
    }
  });

  test(
    'listing updates matching transactions and resets loading on failure',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _TradingService(dio);
      final bloc = TradingPostBloc(
        tradingPostRepository: TradingPostRepository(
          tradingPostService: service,
          itemService: _ItemService(dio),
        ),
      );
      addTearDown(bloc.close);
      var loaded = bloc.stream
          .where((state) => state is LoadedTradingPostState)
          .first;
      bloc.add(LoadTradingPostEvent());
      await loaded;
      loaded = bloc.stream
          .where(
            (state) =>
                state is LoadedTradingPostState &&
                !state.buying.single.loading &&
                state.buying.single.listing != null,
          )
          .first;
      bloc.add(LoadTradingPostListingsEvent(itemId: 42));
      final state = await loaded as LoadedTradingPostState;
      expect(state.buying.single.listing, same(state.selling.single.listing));
      service.failListing = true;
      final failed = bloc.stream
          .where((state) => state is LoadedTradingPostState && state.hasError)
          .first;
      bloc.add(LoadTradingPostListingsEvent(itemId: 42));
      final error = await failed as LoadedTradingPostState;
      expect(error.buying.single.loading, isFalse);
    },
  );
}
