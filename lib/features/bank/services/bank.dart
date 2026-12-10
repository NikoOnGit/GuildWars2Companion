import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/bank/models/material.dart';
import 'package:guildwars2_companion/features/bank/models/material_category.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';

class MaterialCategoryCatalog {
  final List<MaterialCategory> categories;
  final bool incomplete;

  MaterialCategoryCatalog({required this.categories, this.incomplete = false});
}

class BankService {
  Dio dio;

  BankService({required this.dio});

  Future<List<InventoryItem>> getInventory() async {
    final response = await dio.get(Urls.inventoryUrl);

    if (response.statusCode == 200) {
      List items = response.data;
      return items
          .where((a) => a != null)
          .map((a) => _inventoryItem(a))
          .toList();
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<InventoryItem>> getBank() async {
    final response = await dio.get(Urls.bankUrl);

    if (response.statusCode == 200) {
      List items = response.data;
      return items
          .map((a) => a == null ? InventoryItem.empty() : _inventoryItem(a))
          .toList();
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<Material>> getMaterials() async {
    final response = await dio.get(Urls.materialUrl);

    if (response.statusCode == 200) {
      List items = response.data;
      return items.map((a) => Material.fromJson(a)).toList();
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<MaterialCategoryCatalog> getMaterialCategories() async {
    Response response;
    try {
      response = await dio.get(Urls.materialCategoryUrl);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown) {
        rethrow;
      }
      debugPrint('Material categories unavailable: ${error.type.name}');
      return MaterialCategoryCatalog(categories: [], incomplete: true);
    }
    if ((response.statusCode != 200 && response.statusCode != 206) ||
        response.data is! List) {
      debugPrint('Material categories unavailable or malformed');
      return MaterialCategoryCatalog(categories: [], incomplete: true);
    }
    var incomplete = response.statusCode == 206;
    final categories = <int, MaterialCategory>{};
    final duplicates = <int>{};
    for (final entry in response.data as List) {
      try {
        final category = MaterialCategory.fromJson(
          entry as Map<String, dynamic>,
        );
        category.itemsIds.toList();
        if (categories.containsKey(category.id) ||
            duplicates.contains(category.id)) {
          categories.remove(category.id);
          duplicates.add(category.id);
          incomplete = true;
          debugPrint('Duplicate material category ${category.id}');
        } else {
          categories[category.id] = category;
        }
      } on TypeError catch (error) {
        incomplete = true;
        debugPrint('Invalid material category: $error');
      } on FormatException catch (error) {
        incomplete = true;
        debugPrint('Invalid material category: ${error.message}');
      }
    }
    return MaterialCategoryCatalog(
      categories: categories.values.toList(),
      incomplete: incomplete,
    );
  }

  InventoryItem _inventoryItem(Map<String, dynamic> json) {
    final item = InventoryItem.fromJson(json);
    item.upgrades.toList();
    item.infusions.toList();
    return item;
  }
}
