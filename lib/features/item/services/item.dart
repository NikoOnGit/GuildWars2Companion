import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/core/services/cache.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/item/database_configurations/item.dart';
import 'package:guildwars2_companion/features/item/database_configurations/mini.dart';
import 'package:guildwars2_companion/features/item/database_configurations/skin.dart';
import 'package:guildwars2_companion/features/item/enums/item_section.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/item_details.dart';
import 'package:guildwars2_companion/features/item/models/mini.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';

class ItemService {
  final Dio dio;

  late final CacheService<Item> _itemCacheService;
  late final CacheService<Skin> _skinCacheService;
  late final CacheService<Mini> _miniCacheService;

  ItemService({required this.dio}) {
    this._itemCacheService = CacheService<Item>(
      databaseConfiguration: ItemConfiguration(),
      fromJson: (json) => Item.fromJson(json),
      fromMap: (map) => Item.fromDb(map),
      toMap: (item) => item.toDb(),
      idOf: (item) => item.id,
      url: Urls.itemsUrl,
      dio: dio,
      onInvalidCachedEntry: (error, stackTrace) =>
          debugPrint('Invalid cached item: ${error.runtimeType}'),
    );

    this._skinCacheService = CacheService<Skin>(
      databaseConfiguration: SkinConfiguration(),
      fromJson: (json) => Skin.fromJson(json),
      fromMap: (map) => Skin.fromDb(map),
      toMap: (skin) => skin.toDb(),
      idOf: (skin) => skin.id,
      url: Urls.skinsUrl,
      dio: dio,
      onInvalidCachedEntry: (error, stackTrace) =>
          debugPrint('Invalid cached skin: ${error.runtimeType}'),
    );

    this._miniCacheService = CacheService<Mini>(
      databaseConfiguration: MiniConfiguration(),
      fromJson: (json) => Mini.fromJson(json),
      fromMap: (map) => Mini.fromDb(map),
      toMap: (mini) => mini.toDb(),
      idOf: (mini) => mini.id,
      url: Urls.minisUrl,
      dio: dio,
      onInvalidCachedEntry: (error, stackTrace) =>
          debugPrint('Invalid cached mini: ${error.runtimeType}'),
    );
  }

  Future<void> loadCachedData() async {
    await _itemCacheService.load();
    await _skinCacheService.load();
    await _miniCacheService.load();
  }

  Future<void> clearCache() async {
    await _itemCacheService.clear();
    await _skinCacheService.clear();
    await _miniCacheService.clear();
  }

  Future<int> getCachedItemsCount() => _itemCacheService.count();

  Future<int> getCachedSkinsCount() => _skinCacheService.count();

  Future<int> getCachedMinisCount() => _miniCacheService.count();

  Future<List<Item>> getItems(List<int> itemIds) =>
      _itemCacheService.getData(itemIds);

  Future<List<Skin>> getSkins(List<int> skinIds) =>
      _skinCacheService.getData(skinIds);

  Future<List<Item>> getAvailableItems(
    List<int> itemIds, {
    required void Function(Object error, StackTrace stackTrace) onFailure,
  }) => _itemCacheService.getData(itemIds, onFailure: onFailure);

  Future<List<Skin>> getAvailableSkins(
    List<int> skinIds, {
    required void Function(Object error, StackTrace stackTrace) onFailure,
  }) => _skinCacheService.getData(skinIds, onFailure: onFailure);

  Future<List<Mini>> getMinis(List<int> miniIds) =>
      _miniCacheService.getData(miniIds);

  Future<List<Mini>> getAvailableMinis(
    List<int> miniIds, {
    required void Function(Object error, StackTrace stackTrace) onFailure,
  }) => _miniCacheService.getData(miniIds, onFailure: onFailure);

  List<ItemDetail> getItemDetails(Item item) {
    List<ItemDetail> details = [ItemDetail('Rarity', item.rarity)];
    final itemDetails = item.details;
    final weightClass = itemDetails.weightClass;
    final defense = itemDetails.defense;
    final size = itemDetails.size;
    final durationMs = itemDetails.durationMs;
    final effectName = itemDetails.name;
    final charges = itemDetails.charges;
    final minPower = itemDetails.minPower;
    final maxPower = itemDetails.maxPower;

    switch (item.type) {
      case 'Armor':
        details.addAll([
          ItemDetail('Type', GuildWarsUtil.itemTypeToName(item.type)),
          if (weightClass != null)
            ItemDetail(
              'Weight Class',
              GuildWarsUtil.itemTypeToName(weightClass),
            ),
          if (defense != null)
            ItemDetail('Defense', GuildWarsUtil.intToString(defense)),
        ]);
        break;
      case 'Bag':
        if (size != null) {
          details.add(ItemDetail('Size', GuildWarsUtil.intToString(size)));
        }
        break;
      case 'Consumable':
        details.addAll([
          ItemDetail('Type', GuildWarsUtil.itemTypeToName(item.type)),
          if (durationMs != null)
            ItemDetail(
              'Duration',
              GuildWarsUtil.durationToTextString(
                Duration(milliseconds: durationMs),
              ),
            ),
          if (effectName != null) ItemDetail('Effect Type', effectName),
        ]);
        break;
      case 'Gathering':
      case 'Trinket':
      case 'UpgradeComponent':
        details.addAll([
          ItemDetail('Type', GuildWarsUtil.itemTypeToName(item.type)),
        ]);
        break;
      case 'Tool':
        if (charges != null) {
          details.add(
            ItemDetail('Charges', GuildWarsUtil.intToString(charges)),
          );
        }
        break;
      case 'Weapon':
        details.addAll([
          ItemDetail('Type', GuildWarsUtil.itemTypeToName(item.type)),
          if (minPower != null && maxPower != null)
            ItemDetail(
              'Weapon Strength',
              '${GuildWarsUtil.intToString(minPower)} - ${GuildWarsUtil.intToString(maxPower)}',
            ),
          if (defense != null && defense > 0)
            ItemDetail('Defense', GuildWarsUtil.intToString(defense)),
        ]);
        break;
    }

    return details;
  }

  List<String> getFilteredFlags(List<String> flags, ItemSection section) {
    List<String> filteredFlags = flags.where((f) {
      if (f.isEmpty) {
        return false;
      }

      switch (section) {
        case ItemSection.EQUIPMENT:
          if (f == 'HideSuffix') return false;
          return true;
        case ItemSection.BANK:
          if (f == 'NoUnderwater' || f == 'DeleteWarning' || f == 'HideSuffix')
            return false;
          return true;
        case ItemSection.INVENTORY:
          if (f == 'HideSuffix') return false;
          return true;
        case ItemSection.MATERIAL:
          return f != 'NoUnderwater' && f != 'HideSuffix';
        case ItemSection.TRADING_POST:
        default:
          return f != 'HideSuffix';
      }
    }).toList();

    // modify flags based on existence (or not) of another in the filtered list
    if (section == ItemSection.EQUIPMENT) {
      if (filteredFlags.contains('AccountBound')) {
        filteredFlags.remove('AccountBindOnUse');
      }
      if (filteredFlags.contains('SoulBindOnUse')) {
        filteredFlags.remove('SoulBindOnUse');
        filteredFlags.add('Soulbound'); // this is a non-API flag for display
      }
      if (filteredFlags.contains("AccountBindOnUse")) {
        filteredFlags.remove("AccountBindOnUse");
        filteredFlags.remove("AccountBound");
        filteredFlags.add("AccountBound");
      }
    }
    if (filteredFlags.contains('AccountBound') &&
        filteredFlags.contains('AccountBindOnUse') &&
        section == ItemSection.INVENTORY) {
      filteredFlags.remove('AccountBindOnUse');
    }

    filteredFlags.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return filteredFlags;
  }
}
