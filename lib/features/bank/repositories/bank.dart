import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/bank/models/bank_data.dart';
import 'package:guildwars2_companion/features/bank/models/material.dart';
import 'package:guildwars2_companion/features/bank/models/material_category.dart';
import 'package:guildwars2_companion/features/bank/services/bank.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';

class BankRepository {
  final BankService bankService;
  final ItemService itemService;

  BankRepository({required this.bankService, required this.itemService});

  Future<BankData> getBankData() async {
    final networkResults = await Future.wait([
      _loadSection('shared inventory', bankService.getInventory),
      _loadSection('bank', bankService.getBank),
      _loadSection('materials', bankService.getMaterials),
      bankService.getMaterialCategories(),
    ]);

    final inventory = networkResults[0] as List<InventoryItem>?;
    final bank = networkResults[1] as List<InventoryItem>?;
    final materials = networkResults[2] as List<Material>?;
    final categoryCatalog = networkResults[3] as MaterialCategoryCatalog;
    final materialCategories = categoryCatalog.categories;
    var metadataIncomplete = materials != null && categoryCatalog.incomplete;

    List<int> itemIds = [];
    List<int> skinIds = [];

    itemIds.addAll((materials ?? []).map((i) => i.id));

    for (final item in [...?inventory, ...?bank]) {
      if (item.id == -1) continue;
      itemIds.add(item.id);
      if (item.skin != null) {
        skinIds.add(item.skin!);
      }
      itemIds.addAll(item.infusions.whereType<int>());
      itemIds.addAll(item.upgrades.whereType<int>());
    }

    itemIds = itemIds.toSet().toList();
    skinIds = skinIds.toSet().toList();

    void onMetadataFailure(Object error, StackTrace stackTrace) {
      metadataIncomplete = true;
      debugPrint('Bank metadata unavailable: ${error.runtimeType}');
    }

    final metadata = await Future.wait([
      itemService.getAvailableItems(itemIds, onFailure: onMetadataFailure),
      itemService.getAvailableSkins(skinIds, onFailure: onMetadataFailure),
    ]);
    final items = {for (final item in metadata[0] as List<Item>) item.id: item};
    final skins = {for (final skin in metadata[1] as List<Skin>) skin.id: skin};

    for (final entry in [...?inventory, ...?bank]) {
      if (entry.id == -1) continue;
      entry.itemInfo = items[entry.id];
      entry.skinInfo = skins[entry.skin];
      entry.upgradesInfo = entry.upgrades
          .whereType<int>()
          .map((id) => items[id])
          .whereType<Item>()
          .toList();
      entry.infusionsInfo = entry.infusions
          .whereType<int>()
          .map((id) => items[id])
          .whereType<Item>()
          .toList();
      entry.metadataIncomplete =
          entry.itemInfo == null ||
          (entry.skin != null && entry.skinInfo == null) ||
          entry.upgradesInfo.length != entry.upgrades.whereType<int>().length ||
          entry.infusionsInfo.length != entry.infusions.whereType<int>().length;
      if (entry.metadataIncomplete) {
        metadataIncomplete = true;
        debugPrint('Bank item ${entry.id} has missing metadata');
      }
    }

    if (materials != null) {
      final categoriesById = {
        for (final category in materialCategories) category.id: category,
      };
      for (final item in materials) {
        item.itemInfo = items[item.id];
        if (item.itemInfo == null) {
          metadataIncomplete = true;
          debugPrint('Material item ${item.id} was not returned');
        }
        final category = categoriesById.putIfAbsent(item.category, () {
          metadataIncomplete = true;
          debugPrint('Material category ${item.category} was not returned');
          final missing = MaterialCategory(
            id: item.category,
            name: 'Category ${item.category} (details unavailable)',
            itemsIds: [],
            order: 0,
            metadataAvailable: false,
          );
          materialCategories.add(missing);
          return missing;
        });
        category.materials.add(item);
      }
      materialCategories.sort((a, b) {
        if (a.metadataAvailable != b.metadataAvailable) {
          return a.metadataAvailable ? -1 : 1;
        }
        final order = a.order.compareTo(b.order);
        return order != 0 ? order : a.id.compareTo(b.id);
      });
    }

    return BankData(
      bank: bank,
      inventory: inventory,
      materialCategories: materials == null ? null : materialCategories,
      metadataIncomplete: metadataIncomplete,
    );
  }

  Future<T?> _loadSection<T>(String section, Future<T> Function() load) async {
    try {
      return await load();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown) {
        rethrow;
      }
      debugPrint('Bank $section unavailable: ${error.type.name}');
    } on TypeError catch (error) {
      debugPrint('Invalid bank $section response: $error');
    } on FormatException catch (error) {
      debugPrint('Invalid bank $section response: ${error.message}');
    }
    return null;
  }
}
