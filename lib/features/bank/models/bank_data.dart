import 'package:guildwars2_companion/features/bank/models/material_category.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';

class BankData {
  final List<InventoryItem>? bank;
  final List<InventoryItem>? inventory;
  final List<MaterialCategory>? materialCategories;
  final bool metadataIncomplete;

  BankData({
    required this.bank,
    required this.inventory,
    required this.materialCategories,
    this.metadataIncomplete = false,
  });
}
