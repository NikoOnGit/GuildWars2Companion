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
    final wallet = <Currency>[];
    for (final entry in walletEntries) {
      final currency = metadata[entry.id];
      if (currency == null) {
        wallet.add(Currency.withoutMetadata(id: entry.id, value: entry.value));
      } else {
        wallet.add(Currency.fromJson(currency.toJson())..value = entry.value);
      }
    }

    wallet.sort((a, b) {
      if (a.metadataAvailable != b.metadataAvailable) {
        return a.metadataAvailable ? -1 : 1;
      }
      final order = a.order.compareTo(b.order);
      return order != 0 ? order : a.id.compareTo(b.id);
    });
    return wallet;
  }
}
