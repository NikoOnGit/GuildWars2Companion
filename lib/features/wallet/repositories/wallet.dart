import 'package:guildwars2_companion/features/wallet/models/currency.dart';
import 'package:guildwars2_companion/features/wallet/models/wallet.dart';
import 'package:guildwars2_companion/features/wallet/services/wallet.dart';

class WalletRepository {
  final WalletService walletService;

  WalletRepository({required this.walletService});

  Future<List<Currency>> getWallet() async {
    List networkResults = await Future.wait([
      walletService.getCurrency(),
      walletService.getWallet(),
    ]);

    List<Currency> currencies = networkResults[0];
    List<WalletEntry> walletEntries = networkResults[1];

    final metadata = {for (final currency in currencies) currency.id: currency};
    for (final entry in walletEntries) {
      final currency = metadata[entry.id];
      if (currency == null) {
        throw StateError('Currency ${entry.id} was not returned');
      }
      currency.value = entry.value;
    }

    return currencies.where((c) => c.value != null).toList();
  }
}
