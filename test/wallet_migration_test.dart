import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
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

  @override
  Future<List<Currency>> getCurrency() async => [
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
    return [WalletEntry(id: 1, value: 100), WalletEntry(id: 74, value: 8)];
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
      await expectLater(repository.getWallet(), throwsStateError);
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
  });
}
