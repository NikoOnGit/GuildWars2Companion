import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/bank/models/material.dart';
import 'package:guildwars2_companion/features/bank/models/material_category.dart';

void main() {
  test('material categories start empty and preserve their item ids', () {
    final category = MaterialCategory.fromJson({
      'id': 5,
      'name': 'Crafting materials',
      'items': [1, 2],
      'order': 3,
    });
    final material = Material.fromJson({'id': 1, 'category': 5, 'count': 9});

    expect(category.materials, isEmpty);
    expect(material.itemInfo, isNull);
    category.materials.add(material);
    expect(MaterialCategory.fromJson(category.toJson()).itemsIds, [1, 2]);
    expect(Material.fromJson(material.toJson()).count, 9);
  });
}
