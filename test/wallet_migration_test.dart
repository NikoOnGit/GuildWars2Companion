import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/features/wallet/bloc/bloc.dart';
import 'package:guildwars2_companion/features/wallet/models/currency.dart';
import 'package:guildwars2_companion/features/wallet/models/wallet.dart';
import 'package:guildwars2_companion/features/wallet/pages/wallet.dart';
import 'package:guildwars2_companion/features/wallet/repositories/wallet.dart';
import 'package:guildwars2_companion/features/wallet/services/wallet.dart';
import 'package:guildwars2_companion/features/wallet/widgets/button.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _WalletService extends WalletService {
  _WalletService(Dio dio) : super(dio: dio);
  bool missingMetadata = false;
  bool fail = false;
  Object? metadataError;
  bool partialCatalog = false;
  Completer<void>? pendingMetadata;
  int walletCalls = 0;
  List<Currency>? currencies;
  List<WalletEntry> entries = [
    WalletEntry(id: 1, value: 100),
    WalletEntry(id: 74, value: 8),
  ];

  @override
  Future<CurrencyCatalog> getCurrency() async {
    await pendingMetadata?.future;
    if (metadataError != null) throw metadataError!;
    return CurrencyCatalog(
      incomplete: partialCatalog,
      currencies:
          currencies ??
          [
            Currency.fromJson({
              'id': 1,
              'name': 'Coin',
              'description': '',
              'order': 1,
              'icon': '',
            }),
            Currency.fromJson({
              'id': 2,
              'name': 'Karma',
              'description': '',
              'order': 2,
              'icon': '',
            }),
            if (!missingMetadata)
              Currency.fromJson({
                'id': 74,
                'name': '',
                'description': '',
                'order': 3,
                'icon': '',
              }),
          ],
    );
  }

  @override
  Future<List<WalletEntry>> getWallet() async {
    walletCalls++;
    if (fail) throw StateError('wallet unavailable');
    return entries;
  }
}

class _WalletAdapter implements HttpClientAdapter {
  int status = 200;
  String body = '[]';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    body,
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'matches account balances without fabricating missing amounts',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _WalletService(dio);
      final repository = WalletRepository(walletService: service);
      final currencies = (await repository.getWallet()).currencies;
      expect(currencies.map((c) => c.id), [1, 74]);
      expect(currencies.map((c) => c.value), [100, 8]);
      service.missingMetadata = true;
      final partial = (await repository.getWallet()).currencies;
      expect(partial.map((c) => c.id), [1, 74]);
      expect(partial.last.metadataAvailable, isFalse);
      expect(partial.last.value, 8);
    },
  );

  test(
    'sorts newer currencies by API order and preserves unmatched and zero balances',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _WalletService(dio)
        ..currencies = [
          Currency.fromJson({
            'id': 83,
            'name': 'Aether-Rich Sap',
            'description': '',
            'order': 117,
            'icon':
                'https://render.guildwars2.com/file/79F23C52AF0AA29A976877285FF904BCA2D122FE/3710050.png',
          }),
          Currency.fromJson({
            'id': 68,
            'name': 'Imperial Favor',
            'description': '',
            'order': 108,
            'icon':
                'https://render.guildwars2.com/file/D312AE6DB1AE2ECC2494772DF1D312D13B501D4E/2596974.png',
          }),
        ]
        ..entries = [
          WalletEntry(id: 9001, value: 5),
          WalletEntry(id: 83, value: 17),
          WalletEntry(id: 68, value: 0),
        ];
      final repository = WalletRepository(walletService: service);
      final first = (await repository.getWallet()).currencies;
      expect(first.map((c) => c.id), [68, 83, 9001]);
      expect(first.map((c) => c.value), [0, 17, 5]);
      expect(first[1].name, 'Aether-Rich Sap');
      expect(first[1].icon, endsWith('/3710050.png'));
      expect(first.last.metadataAvailable, isFalse);
      service.entries = [WalletEntry(id: 68, value: 4)];
      expect((await repository.getWallet()).currencies.single.value, 4);
      expect(first.first.value, 0);
      expect(service.currencies!.first.value, isNull);
    },
  );

  test('wallet bloc loads and reports errors', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _WalletService(dio);
    final bloc = WalletBloc(
      walletRepository: WalletRepository(walletService: service),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream
        .where((state) => state is LoadedWalletState)
        .first;
    bloc.add(LoadWalletEvent());
    expect((await loaded as LoadedWalletState).currencies.first.value, 100);
    service.fail = true;
    final error = bloc.stream.where((state) => state is ErrorWalletState).first;
    bloc.add(LoadWalletEvent());
    expect(await error, isA<ErrorWalletState>());
  });

  test(
    'metadata outage preserves real balances and requests in parallel',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _WalletService(dio)
        ..pendingMetadata = Completer<void>()
        ..metadataError = DioException(
          requestOptions: RequestOptions(path: '/currencies'),
          type: DioExceptionType.connectionError,
        );
      final repository = WalletRepository(walletService: service);
      final loading = repository.getWallet();
      await Future<void>.delayed(Duration.zero);
      expect(service.walletCalls, 1);
      service.pendingMetadata!.complete();
      final partial = await loading;
      expect(partial.metadataIncomplete, isTrue);
      expect(partial.currencies.map((entry) => entry.id), [1, 74]);
      expect(partial.currencies.map((entry) => entry.value), [100, 8]);
      expect(
        partial.currencies.every((entry) => !entry.metadataAvailable),
        isTrue,
      );
      service.metadataError = null;
      final recovered = await repository.getWallet();
      expect(recovered.metadataIncomplete, isFalse);
      expect(recovered.currencies.first.name, 'Coin');
      service.partialCatalog = true;
      expect((await repository.getWallet()).metadataIncomplete, isTrue);
      service.partialCatalog = false;
      service.metadataError = DioException(
        requestOptions: RequestOptions(path: '/currencies'),
        type: DioExceptionType.cancel,
      );
      await expectLater(repository.getWallet(), throwsA(isA<DioException>()));
      service.metadataError = StateError('unexpected');
      await expectLater(repository.getWallet(), throwsStateError);
      service.entries = [];
      service.metadataError = const FormatException('bad catalog');
      final empty = await repository.getWallet();
      expect(empty.currencies, isEmpty);
      expect(empty.metadataIncomplete, isTrue);
      service.fail = true;
      await expectLater(repository.getWallet(), throwsStateError);
    },
  );

  test(
    'currency catalog isolates malformed entries and partial responses',
    () async {
      final dio = Dio(
        BaseOptions(
          baseUrl: 'https://example.test',
          validateStatus: (_) => true,
        ),
      );
      addTearDown(dio.close);
      final adapter = _WalletAdapter();
      dio.httpClientAdapter = adapter;
      final service = WalletService(dio: dio);
      final valid = {
        'id': 1,
        'name': 'Coin',
        'description': '',
        'order': 1,
        'icon': '',
      };
      adapter.body = jsonEncode([
        valid,
        {'id': 2},
        null,
      ]);
      var catalog = await service.getCurrency();
      expect(catalog.incomplete, isTrue);
      expect(catalog.currencies.single.name, 'Coin');
      adapter.body = jsonEncode([
        valid,
        {...valid, 'name': 'Duplicate'},
      ]);
      catalog = await service.getCurrency();
      expect(catalog.incomplete, isTrue);
      expect(catalog.currencies, isEmpty);
      adapter.status = 206;
      adapter.body = jsonEncode([valid]);
      catalog = await service.getCurrency();
      expect(catalog.incomplete, isTrue);
      expect(catalog.currencies.single.id, 1);
      adapter.status = 200;
      adapter.body = '{}';
      await expectLater(service.getCurrency(), throwsFormatException);
      adapter.status = 503;
      await expectLater(service.getCurrency(), throwsA(isA<DioException>()));
    },
  );

  test(
    'balance API never treats incomplete or malformed results as success',
    () async {
      final dio = Dio(
        BaseOptions(
          baseUrl: 'https://example.test',
          validateStatus: (_) => true,
        ),
      );
      addTearDown(dio.close);
      final adapter = _WalletAdapter();
      dio.httpClientAdapter = adapter;
      final service = WalletService(dio: dio);
      adapter.body = '{}';
      await expectLater(service.getWallet(), throwsFormatException);
      adapter.body = '[{"id":1,"value":3},{"id":1,"value":4}]';
      await expectLater(service.getWallet(), throwsFormatException);
      adapter.body = '[{"id":1}]';
      await expectLater(service.getWallet(), throwsA(isA<TypeError>()));
      adapter.status = 206;
      adapter.body = '[]';
      await expectLater(service.getWallet(), throwsA(isA<DioException>()));
    },
  );

  testWidgets(
    'metadata errors show balances and a retry even for empty wallets',
    (tester) async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _WalletService(dio)
        ..metadataError = DioException(
          requestOptions: RequestOptions(path: '/currencies'),
          type: DioExceptionType.connectionError,
        );
      final bloc = WalletBloc(
        walletRepository: WalletRepository(walletService: service),
      );
      addTearDown(bloc.close);
      final loaded = bloc.stream.where((s) => s is LoadedWalletState).first;
      bloc.add(LoadWalletEvent());
      await loaded;
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(home: WalletPage()),
        ),
      );
      expect(
        find.text('Some currency details are unavailable.'),
        findsOneWidget,
      );
      expect(find.text('Currency 74 (metadata unavailable)'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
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
            home: Scaffold(body: WalletButton()),
          ),
        ),
      );
      expect(find.byTooltip('Currency icon unavailable'), findsOneWidget);
      expect(find.byType(CompanionCachedImage), findsNothing);
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(home: WalletPage()),
        ),
      );
      service.entries = [];
      final empty = bloc.stream.where((s) => s is LoadedWalletState).first;
      bloc.add(LoadWalletEvent());
      await empty;
      await tester.pump();
      expect(
        find.text('Some currency details are unavailable.'),
        findsOneWidget,
      );
      service.metadataError = null;
      final recovered = bloc.stream.where((s) => s is LoadedWalletState).first;
      await tester.tap(find.text('Retry loading wallet'));
      await recovered;
      await tester.pump();
      expect(find.text('Some currency details are unavailable.'), findsNothing);
    },
  );

  testWidgets('wallet retries failures and labels unnamed currency', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _WalletService(dio)..fail = true;
    final bloc = WalletBloc(
      walletRepository: WalletRepository(walletService: service),
    );
    addTearDown(bloc.close);
    final error = bloc.stream.where((s) => s is ErrorWalletState).first;
    bloc.add(LoadWalletEvent());
    await error;

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(home: WalletPage()),
      ),
    );
    expect(
      find.text('Something went wrong while loading the wallet'),
      findsOneWidget,
    );
    service.fail = false;
    final loaded = bloc.stream.where((s) => s is LoadedWalletState).first;
    await tester.tap(find.text('Click here to try again'));
    await loaded;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Currency 74 (name unavailable)'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Karma'), findsNothing);
    expect(find.byTooltip('Currency icon unavailable'), findsOneWidget);
    service.missingMetadata = true;
    final partial = bloc.stream.where((s) => s is LoadedWalletState).first;
    bloc.add(LoadWalletEvent());
    await partial;
    await tester.pump();
    expect(find.text('Currency 74 (metadata unavailable)'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.byType(CompanionCachedImage), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
