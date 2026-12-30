import 'dart:math';

import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/equipment.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';

enum SearchSource { bank, sharedInventory, materials, characters }

enum SearchSourceStatus { available, loading, unavailable, noPermission }

enum SearchLocationType {
  bank,
  sharedInventory,
  materials,
  characterInventory,
  characterEquipment,
}

/// One item within one location, with the quantity found there.
class SearchItem {
  final int id;
  int quantity;
  final Item? item;
  final Skin? skin;
  final List<Item> upgradesInfo;
  final List<Item> infusionsInfo;

  SearchItem({
    required this.id,
    required this.quantity,
    this.item,
    this.skin,
    this.upgradesInfo = const [],
    this.infusionsInfo = const [],
  });
}

class SearchLocation {
  final SearchLocationType type;
  final String? character;
  final List<SearchItem> items;

  SearchLocation(this.type, this.items, {this.character});
}

/// Snapshot of everything that can currently be searched. Kept in memory only.
class ItemSearchIndex {
  final List<SearchLocation> locations;
  final Map<SearchSource, SearchSourceStatus> sources;

  /// Items without a name can only be found by ID.
  final bool missingDetails;

  ItemSearchIndex._(this.locations, this.sources, this.missingDetails);

  bool get incomplete =>
      missingDetails ||
      sources.values.any((status) => status != SearchSourceStatus.available);

  factory ItemSearchIndex.from({
    required BankState bankState,
    required CharacterState characterState,
    required List<String> permissions,
  }) {
    final locations = <SearchLocation>[];
    final sources = <SearchSource, SearchSourceStatus>{};
    final hasInventories = permissions.contains('inventories');

    void addLocation(
      SearchLocationType type,
      Iterable<SearchItem> entries, {
      String? character,
    }) {
      final merged = <int, SearchItem>{};
      for (final entry in entries) {
        final existing = merged[entry.id];
        if (existing == null) {
          merged[entry.id] = entry;
        } else {
          existing.quantity += entry.quantity;
        }
      }
      if (merged.isNotEmpty) {
        locations.add(
          SearchLocation(type, merged.values.toList(), character: character),
        );
      }
    }

    void addBankSource<T>(
      SearchSource source,
      SearchLocationType type,
      List<T>? Function(LoadedBankState state) read,
      Iterable<SearchItem> Function(List<T> values) convert,
    ) {
      if (!hasInventories) {
        sources[source] = SearchSourceStatus.noPermission;
        return;
      }
      if (bankState is LoadingBankState) {
        sources[source] = SearchSourceStatus.loading;
        return;
      }
      final values = bankState is LoadedBankState ? read(bankState) : null;
      if (values == null) {
        sources[source] = SearchSourceStatus.unavailable;
        return;
      }
      sources[source] = SearchSourceStatus.available;
      addLocation(type, convert(values));
    }

    addBankSource<InventoryItem>(
      SearchSource.bank,
      SearchLocationType.bank,
      (state) => state.bank,
      _inventoryItems,
    );
    addBankSource<InventoryItem>(
      SearchSource.sharedInventory,
      SearchLocationType.sharedInventory,
      (state) => state.inventory,
      _inventoryItems,
    );
    addBankSource(
      SearchSource.materials,
      SearchLocationType.materials,
      (state) => state.materialCategories,
      (categories) => categories
          .expand((category) => category.materials)
          .where((material) => material.count > 0)
          .map(
            (material) => SearchItem(
              id: material.id,
              quantity: material.count,
              item: material.itemInfo,
            ),
          ),
    );

    // Character bags and equipment are only returned with both permissions.
    if (!hasInventories || !permissions.contains('characters')) {
      sources[SearchSource.characters] = SearchSourceStatus.noPermission;
    } else if (characterState is LoadedCharactersState &&
        (characterState.itemsLoaded || characterState.itemsError)) {
      // Quantities and IDs stay valid if only the item details failed.
      sources[SearchSource.characters] = characterState.itemsError
          ? SearchSourceStatus.unavailable
          : SearchSourceStatus.available;
      for (final character in characterState.characters) {
        addLocation(
          SearchLocationType.characterInventory,
          _bagItems(character),
          character: character.name,
        );
        addLocation(
          SearchLocationType.characterEquipment,
          _equippedItems(character),
          character: character.name,
        );
      }
    } else {
      sources[SearchSource.characters] = characterState is ErrorCharactersState
          ? SearchSourceStatus.unavailable
          : SearchSourceStatus.loading;
    }

    return ItemSearchIndex._(
      locations,
      sources,
      locations.any(
        (location) => location.items.any((entry) => entry.item == null),
      ),
    );
  }

  /// Matches an exact item ID or part of an item name.
  List<SearchLocation> search(String query) {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return [];
    final id = int.tryParse(text);
    bool matches(SearchItem entry) =>
        entry.id == id ||
        (entry.item?.name.toLowerCase().contains(text) ?? false);

    return [
      for (final location in locations)
        if (location.items.any(matches))
          SearchLocation(
            location.type,
            location.items.where(matches).toList(),
            character: location.character,
          ),
    ];
  }

  static Iterable<SearchItem> _inventoryItems(List<InventoryItem> entries) =>
      entries
          .where((entry) => entry.id != -1)
          .map(
            (entry) => SearchItem(
              id: entry.id,
              quantity: entry.count,
              item: entry.itemInfo,
              skin: entry.skinInfo,
              upgradesInfo: entry.upgradesInfo,
              infusionsInfo: entry.infusionsInfo,
            ),
          );

  static Iterable<SearchItem> _bagItems(Character character) sync* {
    for (final bag in character.bags) {
      yield SearchItem(id: bag.id, quantity: 1, item: bag.itemInfo);
      yield* _inventoryItems(bag.inventory);
    }
  }

  /// The API repeats equipment in the character and every equipment tab using
  /// it, so the quantity is the highest count in any one of those lists.
  static Iterable<SearchItem> _equippedItems(Character character) {
    final result = <int, SearchItem>{};
    for (final list in [
      character.equipment,
      for (final tab in character.equipmentTabs) tab.equipment,
    ]) {
      final byId = <int, List<Equipment>>{};
      for (final entry in list) {
        byId.putIfAbsent(entry.id, () => []).add(entry);
      }
      for (final MapEntry(key: id, value: entries) in byId.entries) {
        final first = entries.first;
        final existing = result[id];
        if (existing == null) {
          result[id] = SearchItem(
            id: id,
            quantity: entries.length,
            item: first.itemInfo,
            skin: first.skinInfo,
            upgradesInfo: first.upgradesInfo,
            infusionsInfo: first.infusionsInfo,
          );
        } else {
          existing.quantity = max(existing.quantity, entries.length);
        }
      }
    }
    return result.values;
  }
}
