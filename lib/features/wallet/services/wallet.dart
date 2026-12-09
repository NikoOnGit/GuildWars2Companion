import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/wallet/models/currency.dart';
import 'package:guildwars2_companion/features/wallet/models/wallet.dart';

class CurrencyCatalog {
  final List<Currency> currencies;
  final bool incomplete;

  CurrencyCatalog({required this.currencies, this.incomplete = false});
}

class WalletService {
  Dio dio;

  WalletService({required this.dio});

  Future<CurrencyCatalog> getCurrency() async {
    final response = await dio.get(Urls.currencyUrl);

    if (response.statusCode == 200 || response.statusCode == 206) {
      final values = response.data;
      if (values is! List) {
        throw const FormatException('Invalid currency metadata collection');
      }
      var incomplete = response.statusCode == 206;
      final currencies = <Currency>[];
      final seen = <int>{};
      final duplicates = <int>{};
      for (final value in values) {
        try {
          final currency = Currency.fromJson(value as Map<String, dynamic>);
          if (!seen.add(currency.id)) {
            duplicates.add(currency.id);
            incomplete = true;
            debugPrint('Duplicate currency metadata: ${currency.id}');
          } else {
            currencies.add(currency);
          }
        } on TypeError catch (error) {
          debugPrint('Invalid currency metadata: $error');
          incomplete = true;
        } on FormatException catch (error) {
          debugPrint('Invalid currency metadata: ${error.message}');
          incomplete = true;
        }
      }
      currencies.removeWhere((currency) => duplicates.contains(currency.id));
      return CurrencyCatalog(currencies: currencies, incomplete: incomplete);
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<WalletEntry>> getWallet() async {
    final response = await dio.get(Urls.walletUrl);

    if (response.statusCode == 200) {
      final walletEntries = response.data;
      if (walletEntries is! List) {
        throw const FormatException('Invalid wallet balance collection');
      }
      final entries = walletEntries
          .map((a) => WalletEntry.fromJson(a as Map<String, dynamic>))
          .toList();
      if (entries.map((entry) => entry.id).toSet().length != entries.length) {
        throw const FormatException('Duplicate wallet balance IDs');
      }
      return entries;
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }
}
