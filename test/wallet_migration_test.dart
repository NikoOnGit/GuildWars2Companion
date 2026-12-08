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
import 'package:material_ui/material_ui.dart';

class _WalletService extends WalletService {
  _WalletService(Dio dio) : super(dio: dio);
  bool missingMetadata = false;
  bool fail = false;
  List<Currency>? currencies;
  List<WalletEntry> entries = [
    WalletEntry(id: 1, value: 100),
    WalletEntry(id: 74, value: 8),
  ];

  @override
  Future<List<Currency>> getCurrency() async =>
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
      ];

  @override
  Future<List<WalletEntry>> getWallet() async {
    if (fail) throw StateError('wallet unavailable');
    return entries;
  }
}

void main() {
  test(
    'matches account balances without fabricating missing amounts',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _WalletService(dio);
      final repository = WalletRepository(walletService: service);
      final currencies = await repository.getWallet();
      expect(currencies.map((c) => c.id), [1, 74]);
      expect(currencies.map((c) => c.value), [100, 8]);
      service.missingMetadata = true;
      final partial = await repository.getWallet();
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
      final first = await repository.getWallet();
      expect(first.map((c) => c.id), [68, 83, 9001]);
      expect(first.map((c) => c.value), [0, 17, 5]);
      expect(first[1].name, 'Aether-Rich Sap');
      expect(first[1].icon, endsWith('/3710050.png'));
      expect(first.last.metadataAvailable, isFalse);
      service.entries = [WalletEntry(id: 68, value: 4)];
      expect((await repository.getWallet()).single.value, 4);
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
