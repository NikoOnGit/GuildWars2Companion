import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/trading_post/bloc/bloc.dart';
import 'package:guildwars2_companion/features/trading_post/models/delivery.dart';
import 'package:guildwars2_companion/features/trading_post/models/listing.dart';
import 'package:guildwars2_companion/features/trading_post/models/price.dart';
import 'package:guildwars2_companion/features/trading_post/models/transaction.dart';
import 'package:guildwars2_companion/features/trading_post/models/trading_post_data.dart';
import 'package:guildwars2_companion/features/trading_post/pages/trading_post.dart';
import 'package:guildwars2_companion/features/trading_post/pages/trading_post_item.dart';
import 'package:guildwars2_companion/features/trading_post/repositories/trading_post.dart';
import 'package:guildwars2_companion/features/trading_post/services/trading_post.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'support/api_fixture.dart';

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
  bool failData = false;
  String? failedSection;
  bool failDelivery = false;

  @override
  Future<List<TradingPostTransaction>> getTransactions(
    String time,
    String type,
  ) async {
    if (failData) throw StateError('Transactions unavailable');
    if (failedSection == '$time/$type') {
      throw DioException(
        requestOptions: RequestOptions(path: '$time/$type'),
        type: DioExceptionType.connectionTimeout,
      );
    }
    return time == 'current' ? [transaction(type == 'buys' ? 1 : 2, 42)] : [];
  }

  @override
  Future<TradingPostDelivery> getDelivery() async {
    if (failDelivery) {
      throw DioException(
        requestOptions: RequestOptions(path: 'delivery'),
        type: DioExceptionType.connectionTimeout,
      );
    }
    return TradingPostDelivery(
      coins: 99,
      items: [DeliveryItem(id: 42, count: 3)],
    );
  }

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

  @override
  Future<List<Item>> getAvailableItems(
    List<int> ids, {
    required void Function(Object error, StackTrace stackTrace) onFailure,
  }) => getItems(ids);
}

void main() {
  testWidgets(
    'French trading post identifies and retries unavailable sections',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final dio = Dio();
      addTearDown(dio.close);
      final service = _TradingService(dio)
        ..failedSection = 'current/buys'
        ..failDelivery = true;
      final bloc = TradingPostBloc(
        tradingPostRepository: TradingPostRepository(
          tradingPostService: service,
          itemService: _ItemService(dio),
        ),
      );
      addTearDown(bloc.close);
      bloc.add(LoadTradingPostEvent());
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            locale: const Locale('fr'),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: TradingPostPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Transactions indisponibles.'), findsOneWidget);
      expect(find.text('Livraison indisponible.'), findsOneWidget);
      service
        ..failedSection = null
        ..failDelivery = false;
      await tester.tap(find.text('Réessayer').first);
      await tester.pumpAndSettle();
      expect(find.text('Item 42'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('French delivery shows missing item quantities', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio();
    addTearDown(dio.close);
    final bloc = TradingPostBloc(
      tradingPostRepository: TradingPostRepository(
        tradingPostService: _TradingService(dio),
        itemService: _ItemService(dio)..missing = true,
      ),
    );
    addTearDown(bloc.close);
    bloc.add(LoadTradingPostEvent());
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: TradingPostPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fonds : '));
    await tester.pumpAndSettle();
    expect(
      find.text('Objet 42\nQuantité : 3\nDétails indisponibles'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('French listings identify buyers and empty offers', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final items = _ItemService(dio);
    final bloc = TradingPostBloc(
      tradingPostRepository: TradingPostRepository(
        tradingPostService: _TradingService(dio),
        itemService: items,
      ),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere((s) => s is LoadedTradingPostState);
    bloc.add(LoadTradingPostEvent());
    await loaded;
    bloc.add(LoadTradingPostListingsEvent(itemId: 42));
    final item = (await items.getItems([42])).single;
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: TradingPostItemPage(item: item),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Acheteurs'), findsOneWidget);
    expect(find.text('Aucune commande trouvée'), findsOneWidget);
    await tester.tap(find.text('Vendeurs'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun objet trouvé'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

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
    'repository retains transactions when item metadata is missing',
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
      expect(data.tradingPostDelivery!.items.single.itemInfo!.id, 42);
      items.missing = true;
      final partial = await repository.getTradingPostData();
      expect(partial.metadataIncomplete, isTrue);
      expect(partial.buying.single.quantity, 2);
      expect(partial.buying.single.itemInfo, isNull);
      expect(partial.tradingPostDelivery!.items.single.count, 3);
    },
  );

  test(
    'transaction and delivery failures are independent and recover',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _TradingService(dio)
        ..failedSection = 'current/buys'
        ..failDelivery = true;
      final repository = TradingPostRepository(
        tradingPostService: service,
        itemService: _ItemService(dio),
      );
      final partial = await repository.getTradingPostData();
      expect(partial.unavailableSections, {
        TradingPostSection.buying,
        TradingPostSection.delivery,
      });
      expect(partial.selling.single.quantity, 2);
      expect(partial.tradingPostDelivery, isNull);
      service
        ..failedSection = null
        ..failDelivery = false;
      final recovered = await repository.getTradingPostData();
      expect(recovered.unavailableSections, isEmpty);
      expect(recovered.buying.single.quantity, 2);
      expect(recovered.tradingPostDelivery!.coins, 99);
    },
  );

  testWidgets('failed sections show retries while other transactions remain', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _TradingService(dio)
      ..failedSection = 'current/buys'
      ..failDelivery = true;
    final bloc = TradingPostBloc(
      tradingPostRepository: TradingPostRepository(
        tradingPostService: service,
        itemService: _ItemService(dio),
      ),
    );
    addTearDown(bloc.close);
    bloc.add(LoadTradingPostEvent());
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: TradingPostPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Transactions unavailable.'), findsOneWidget);
    expect(find.text('Delivery unavailable.'), findsOneWidget);
    await tester.tap(find.text('Selling'));
    await tester.pumpAndSettle();
    expect(find.text('Item 42'), findsOneWidget);
    service
      ..failedSection = null
      ..failDelivery = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery unavailable.'), findsNothing);
    await tester.tap(find.text('Buying'));
    await tester.pumpAndSettle();
    expect(find.text('Item 42'), findsOneWidget);
  });

  testWidgets('missing item metadata keeps transaction and delivery counts', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final bloc = TradingPostBloc(
      tradingPostRepository: TradingPostRepository(
        tradingPostService: _TradingService(dio),
        itemService: _ItemService(dio)..missing = true,
      ),
    );
    addTearDown(bloc.close);
    bloc.add(LoadTradingPostEvent());
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: TradingPostPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Item 42 (details unavailable)'), findsOneWidget);
    expect(find.text('Some item details are unavailable.'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.text('Funds: '));
    await tester.pumpAndSettle();
    expect(
      find.text('Item 42\nQuantity: 3\nDetails unavailable'),
      findsOneWidget,
    );
  });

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
            locale: const Locale('en'),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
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

  test(
    'listing requests cannot resurrect data after a failed full reload',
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
      final loaded = bloc.stream.firstWhere((s) => s is LoadedTradingPostState);
      bloc.add(LoadTradingPostEvent());
      await loaded;
      service.failData = true;
      final failed = bloc.stream.firstWhere((s) => s is ErrorTradingPostState);
      bloc.add(LoadTradingPostEvent());
      await failed;
      final next = bloc.stream.first;
      bloc.add(LoadTradingPostListingsEvent(itemId: 42));
      expect(await next, isA<ErrorTradingPostState>());
    },
  );

  for (final status in [403, 503]) {
    testWidgets(
      'listing page retries transactions and listings after HTTP $status',
      (tester) async {
        final buying = '${Urls.tradingPostTransactionsUrl}current/buys';
        final api = ApiFixture({
          buying: [transaction(1, 42).toJson()],
          '${Urls.tradingPostTransactionsUrl}current/sells': [],
          '${Urls.tradingPostTransactionsUrl}history/buys': [],
          '${Urls.tradingPostTransactionsUrl}history/sells': [],
          Urls.tradingPostDeliveryUrl: {'coins': 0, 'items': []},
          '${Urls.tradingPostListingsUrl}42': {
            'id': 42,
            'buys': [],
            'sells': [],
          },
        });
        addTearDown(api.dio.close);
        final items = _ItemService(api.dio);
        final bloc = TradingPostBloc(
          tradingPostRepository: TradingPostRepository(
            tradingPostService: TradingPostService(dio: api.dio),
            itemService: items,
          ),
        );
        addTearDown(bloc.close);
        api.statusCodes[buying] = status;
        bloc.add(LoadTradingPostEvent());
        final item = (await items.getItems([42])).single;
        await tester.pumpWidget(
          BlocProvider.value(
            value: bloc,
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: [
                ...GlobalMaterialLocalizations.delegates,
                ...AppLocalizations.localizationsDelegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: TradingPostItemPage(item: item),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Click here to try again'), findsOneWidget);
        api.statusCodes.clear();
        await tester.tap(find.text('Click here to try again'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        expect(find.text('No orders found'), findsOneWidget);
        expect(
          api.requests.where(
            (r) => r.path == '${Urls.tradingPostListingsUrl}42',
          ),
          hasLength(1),
        );
        if (status == 403) {
          api.responses[buying] = [];
          bloc.add(LoadTradingPostEvent());
          await tester.pumpAndSettle();
          await tester.tap(find.text('Click here to try again'));
          await tester.pumpAndSettle();
          final previousRequests = api.requests
              .where((r) => r.path == buying)
              .length;
          await tester.tap(find.text('Click here to try again'));
          await tester.pumpAndSettle();
          expect(
            api.requests.where((r) => r.path == buying).length,
            previousRequests + 1,
          );
          expect(find.byType(CircularProgressIndicator), findsNothing);
        }
      },
    );
  }
}
