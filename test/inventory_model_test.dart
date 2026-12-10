import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/bank/models/material.dart';
import 'package:guildwars2_companion/features/bank/repositories/bank.dart';
import 'package:guildwars2_companion/features/bank/services/bank.dart';
import 'package:guildwars2_companion/features/character/models/bags.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';

Item item(int id) => Item.fromJson({
  'id': id,
  'name': 'Item $id',
  'type': 'Consumable',
  'level': 0,
  'rarity': 'Basic',
  'vendor_value': 1,
});

class _BankService extends BankService {
  _BankService(Dio dio) : super(dio: dio);

  @override
  Future<List<InventoryItem>> getInventory() async => [];
  @override
  Future<List<InventoryItem>> getBank() async => [
    InventoryItem.empty(),
    InventoryItem.fromJson({
      'id': 42,
      'count': 5,
      'upgrades': [7, null],
      'infusions': [8],
    }),
  ];
  @override
  Future<List<Material>> getMaterials() async => [];
  @override
  Future<MaterialCategoryCatalog> getMaterialCategories() async =>
      MaterialCategoryCatalog(categories: []);
}

class _ItemService extends ItemService {
  _ItemService(Dio dio) : super(dio: dio);
  List<int> requestedItems = [];
  List<int> requestedSkins = [];

  @override
  Future<List<Item>> getItems(List<int> ids) async {
    requestedItems = ids;
    return ids.map(item).toList();
  }

  @override
  Future<List<Skin>> getSkins(List<int> ids) async {
    requestedSkins = ids;
    return [];
  }

  @override
  Future<List<Item>> getAvailableItems(
    List<int> ids, {
    required void Function(Object, StackTrace) onFailure,
  }) => getItems(ids);

  @override
  Future<List<Skin>> getAvailableSkins(
    List<int> ids, {
    required void Function(Object, StackTrace) onFailure,
  }) => getSkins(ids);
}

void main() {
  test('bag and inventory preserve empty slots and optional item data', () {
    final bag = Bags.fromJson({
      'id': 2,
      'size': 3,
      'inventory': [
        null,
        {
          'id': 42,
          'count': 5,
          'upgrades': [7, null],
          'infusions': [8],
        },
      ],
    });
    expect(bag.inventory.first.id, -1);
    final entry = bag.inventory.last;
    expect(entry.skin, isNull);
    expect(entry.charges, isNull);
    expect(entry.upgrades, [7, null]);
    final copy = Bags.fromJson(bag.toJson());
    expect(copy.inventory.first.id, -1);
    expect(copy.inventory.last.upgrades, [7, null]);
    expect(copy.inventory.last.infusions, [8]);
  });

  test('bank preserves null slots and does not request their ids', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final items = _ItemService(dio);
    final result = await BankRepository(
      bankService: _BankService(dio),
      itemService: items,
    ).getBankData();

    final bank = result.bank!;
    expect(bank.map((entry) => entry.id), [-1, 42]);
    expect(items.requestedItems, [42, 8, 7]);
    expect(items.requestedSkins, isEmpty);
    expect(bank.last.itemInfo?.id, 42);
    expect(bank.last.upgradesInfo.single.id, 7);
    expect(bank.last.infusionsInfo.single.id, 8);
  });

  test('missing inventory references are reported', () {
    final entry = InventoryItem(id: 42, count: 1, upgrades: [7]);
    expect(() => entry.resolveDetails([item(42)], []), throwsStateError);
  });

  test(
    'bank service maps empty API slots without losing their positions',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: [
                null,
                {'id': 42, 'count': 5},
                null,
              ],
            ),
          ),
        ),
      );
      final bank = await BankService(dio: dio).getBank();
      expect(bank.map((entry) => entry.id), [-1, 42, -1]);
    },
  );
}
