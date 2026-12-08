import 'package:guildwars2_companion/features/bank/models/bank_data.dart';
import 'package:guildwars2_companion/features/bank/models/material.dart';
import 'package:guildwars2_companion/features/bank/models/material_category.dart';
import 'package:guildwars2_companion/features/bank/services/bank.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/item_references.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';

class BankRepository {
  final BankService bankService;
  final ItemService itemService;

  BankRepository({required this.bankService, required this.itemService});

  Future<BankData> getBankData() async {
    List networkResults = await Future.wait([
      bankService.getInventory(),
      bankService.getBank(),
      bankService.getMaterials(),
      bankService.getMaterialCategories(),
    ]);

    List<InventoryItem> inventory = networkResults[0];
    List<InventoryItem> bank = networkResults[1];
    List<Material> materials = networkResults[2];
    List<MaterialCategory> materialCategories = networkResults[3];

    List<int> itemIds = [];
    List<int> skinIds = [];

    itemIds.addAll(materials.map((i) => i.id).toList());

    for (final item in [...inventory, ...bank]) {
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

    List<Item> items = await itemService.getItems(itemIds);
    List<Skin> skins = await itemService.getSkins(skinIds);

    inventory.forEach((item) {
      item.resolveDetails(items, skins);
    });

    bank.forEach((item) {
      item.resolveDetails(items, skins);
    });

    materials.forEach((item) {
      item.itemInfo = requireItemReference(items, item.id);
      final category = materialCategories
          .where((c) => c.id == item.category)
          .firstOrNull;
      if (category == null) {
        throw StateError('Material category ${item.category} was not returned');
      }
      category.materials.add(item);
    });
    materialCategories.sort((a, b) => a.order.compareTo(b.order));

    return BankData(
      bank: bank,
      inventory: inventory,
      materialCategories: materialCategories,
    );
  }
}
