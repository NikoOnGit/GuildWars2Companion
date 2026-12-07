import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/mini.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';

void main() {
  Map<String, dynamic> itemJson() => {
    'id': 42,
    'name': 'Test consumable',
    'type': 'Consumable',
    'level': 0,
    'rarity': 'Basic',
    'vendor_value': 1,
  };

  test('optional item fields and old empty cache flags are readable', () {
    final item = Item.fromJson(itemJson());
    expect(item.description, isNull);
    expect(item.icon, isNull);
    expect(item.flags, isEmpty);
    expect(item.details.durationMs, isNull);

    final cached = item.toDb();
    cached['flags'] = null;
    expect(Item.fromDb(cached).flags, isEmpty);
    cached['flags'] = '';
    expect(Item.fromDb(cached).flags, isEmpty);
  });

  test('item details and flags survive JSON and cache round trips', () {
    final item = Item.fromJson({
      ...itemJson(),
      'description': 'Item description',
      'flags': ['AccountBound', 'AccountBound', 'NoSell'],
      'details': {
        'name': 'Effect',
        'description': 'Effect text',
        'duration_ms': 1000,
      },
    });

    expect(item.flags, ['AccountBound', 'NoSell']);
    final fromJson = Item.fromJson(item.toJson());
    final fromCache = Item.fromDb(item.toDb());
    for (final copy in [fromJson, fromCache]) {
      expect(copy.flags, ['AccountBound', 'NoSell']);
      expect(copy.details.description, 'Effect text');
      expect(copy.details.durationMs, 1000);
    }
  });

  test('missing item-specific details do not produce fabricated stats', () {
    final dio = Dio();
    addTearDown(dio.close);
    final service = ItemService(dio: dio);
    final item = Item.fromJson(itemJson());

    final details = service.getItemDetails(item);
    expect(details.map((detail) => detail.title), ['Rarity', 'Type']);
  });

  test('present item-specific details remain visible', () {
    final dio = Dio();
    addTearDown(dio.close);
    final item = Item.fromJson({
      ...itemJson(),
      'type': 'Weapon',
      'details': {'min_power': 100, 'max_power': 200, 'defense': 5},
    });

    final details = ItemService(dio: dio).getItemDetails(item);
    expect({
      for (final detail in details) detail.title: detail.value,
    }, containsPair('Weapon Strength', '100 - 200'));
    expect({
      for (final detail in details) detail.title: detail.value,
    }, containsPair('Defense', '5'));
  });

  test('skin and miniature cache entries preserve nullable fields', () {
    final skin = Skin.fromJson({
      'id': 1,
      'name': 'Test skin',
      'type': 'Armor',
      'rarity': 'Basic',
    });
    final mini = Mini.fromJson({'id': 2, 'name': 'Test mini'});

    expect(Skin.fromDb(skin.toDb()).icon, isNull);
    final cachedMini = Mini.fromDb(mini.toDb());
    expect(cachedMini.icon, isNull);
    expect(cachedMini.order, isNull);
    expect(cachedMini.itemId, isNull);
  });
}
