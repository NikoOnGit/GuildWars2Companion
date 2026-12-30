import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/bank/services/bank.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/farm_tracking/models/farm_snapshot.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:guildwars2_companion/features/wallet/models/currency.dart';
import 'package:guildwars2_companion/features/wallet/services/wallet.dart';

class FarmTrackingRepository {
  final BankService bankService;
  final CharacterService characterService;
  final ItemService itemService;
  final WalletService walletService;

  FarmTrackingRepository({
    required this.bankService,
    required this.characterService,
    required this.itemService,
    required this.walletService,
  });

  /// Reads each permitted source independently. Only IDs and counts are needed.
  Future<FarmSnapshot> takeSnapshot(List<String> permissions) async {
    final counts = <SearchSource, Map<int, int>>{};

    Future<void> read(
      SearchSource source,
      Future<Iterable<(int, int)>> Function() load,
    ) async {
      try {
        final totals = <int, int>{};
        for (final (id, count) in await load()) {
          if (id == -1 || count == 0) continue;
          totals.update(id, (total) => total + count, ifAbsent: () => count);
        }
        counts[source] = totals;
      } catch (error) {
        debugPrint('Farm tracking ${source.name}: ${error.runtimeType}');
      }
    }

    (int, int) stack(InventoryItem entry) => (entry.id, entry.count);

    Map<int, int>? wallet;
    Future<void> readWallet() async {
      try {
        wallet = {
          for (final entry in await walletService.getWallet())
            entry.id: entry.value,
        };
      } catch (error) {
        debugPrint('Farm tracking wallet: ${error.runtimeType}');
      }
    }

    await Future.wait([
      if (permissions.contains('wallet')) readWallet(),
      if (permissions.contains('inventories')) ...[
        read(
          SearchSource.bank,
          () async => (await bankService.getBank()).map(stack),
        ),
        read(
          SearchSource.sharedInventory,
          () async => (await bankService.getInventory()).map(stack),
        ),
        read(
          SearchSource.materials,
          () async => (await bankService.getMaterials()).map(
            (material) => (material.id, material.count),
          ),
        ),
        if (permissions.contains('characters'))
          read(SearchSource.characters, () async {
            final characters = await characterService.getCharacters();
            return [
              for (final character in characters)
                for (final entry in [
                  ...ItemSearchIndex.bagItems(character),
                  ...ItemSearchIndex.equippedItems(character),
                ])
                  (entry.id, entry.quantity),
            ];
          }),
      ],
    ]);

    return FarmSnapshot(
      takenAt: DateTime.now(),
      counts: counts,
      wallet: wallet,
    );
  }

  /// Currencies without metadata are left out and shown by ID.
  Future<Map<int, Currency>> getCurrencies(List<int> ids) async {
    if (ids.isEmpty) return {};
    try {
      final catalog = await walletService.getCurrency();
      return {
        for (final currency in catalog.currencies)
          if (ids.contains(currency.id)) currency.id: currency,
      };
    } catch (error) {
      debugPrint('Farm tracking currencies: ${error.runtimeType}');
      return {};
    }
  }

  /// Items that cannot be resolved are left out and shown by ID.
  Future<Map<int, Item>> getItems(List<int> ids) async {
    if (ids.isEmpty) return {};
    try {
      final items = await itemService.getAvailableItems(
        ids,
        onFailure: (error, _) =>
            debugPrint('Farm tracking items: ${error.runtimeType}'),
      );
      return {for (final item in items) item.id: item};
    } catch (error) {
      debugPrint('Farm tracking items: ${error.runtimeType}');
      return {};
    }
  }
}
