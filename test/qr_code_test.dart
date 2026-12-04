import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/pages/qr_code.dart';
import 'package:guildwars2_companion/features/account/repositories/account.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class _Scanner extends Fake implements QRViewController {
  final scans = StreamController<Barcode>();
  bool disposed = false;

  @override
  Stream<Barcode> get scannedDataStream => scans.stream;

  @override
  void dispose() {
    disposed = true;
    scans.close();
  }

  void scan(String value) =>
      scans.add(Barcode(value, BarcodeFormat.qrcode, null));
}

class _Repository extends AccountRepository {
  final requested = <String>[];
  final responses = <Completer<Account>>[];
  final saved = <TokenEntry>[];

  _Repository() : super(accountService: null, tokenService: null);

  @override
  Future<bool> tokenPresent() async => false;

  @override
  Future<List<TokenEntry>> getTokens() async => [];

  @override
  Future<Account> getAccount(String token) {
    requested.add(token);
    final response = Completer<Account>();
    responses.add(response);
    return response.future;
  }

  @override
  Future<void> addToken(TokenEntry token) async {
    saved.add(token);
  }
}

void main() {
  testWidgets('accepts barcode payloads once and ignores scans while loading',
      (tester) async {
    final repository = _Repository();
    final bloc = AccountBloc(accountRepository: repository);
    final scanner = _Scanner();
    await tester.pumpWidget(BlocProvider<AccountBloc>.value(
      value: bloc,
      child: MaterialApp(home: QrCodePage()),
    ));
    await tester.pump();
    tester.widget<QRView>(find.byType(QRView)).onQRViewCreated(scanner);

    scanner.scan('');
    scanner.scan('test-token-one');
    scanner.scan('test-token-two');
    await tester.pump();
    expect(repository.requested, ['test-token-one']);

    scanner.scan('test-token-two');
    await tester.pump();
    expect(repository.requested, ['test-token-one']);

    repository.responses.first.completeError(Exception('invalid token'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Network error'), findsOneWidget);

    scanner.scan('test-token-one');
    await tester.pump();
    expect(repository.requested, ['test-token-one']);

    scanner.scan('test-token-two');
    await tester.pump();
    expect(repository.requested, ['test-token-one', 'test-token-two']);

    await tester.pumpWidget(const SizedBox());
    expect(scanner.disposed, isTrue);
    repository.responses.last.completeError(Exception('invalid token'));
    await tester.pump();
    bloc.close();
    await tester.pump();
  });

  testWidgets('closes the scanner after successfully adding a token',
      (tester) async {
    final repository = _Repository();
    final bloc = AccountBloc(accountRepository: repository);
    final scanner = _Scanner();
    await tester.pumpWidget(BlocProvider<AccountBloc>.value(
      value: bloc,
      child: MaterialApp(home: const Scaffold(body: Text('Accounts'))),
    ));
    await tester.pump();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute(builder: (_) => QrCodePage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    tester.widget<QRView>(find.byType(QRView)).onQRViewCreated(scanner);

    scanner.scan('test-token');
    await tester.pump();
    repository.responses.single.complete(Account(name: 'Test account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(repository.saved.single.token, 'test-token');
    expect(find.byType(QrCodePage), findsNothing);
    expect(find.text('Accounts'), findsOneWidget);
    expect(scanner.disposed, isTrue);
    await tester.pumpWidget(const SizedBox());
    bloc.close();
    await tester.pump();
  });
}
