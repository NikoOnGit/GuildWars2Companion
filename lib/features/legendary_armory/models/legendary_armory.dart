import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/legendary_armory/models/armor_source.dart';

enum LegendaryGroup {
  weapons,
  heavyArmor,
  mediumArmor,
  lightArmor,
  backItems,
  trinkets,
  upgrades,
  other,
}

class LegendaryEntry {
  final int id;
  final int maxCount;

  /// How many of this legendary are unlocked; zero when missing.
  final int count;
  final Item? item;

  LegendaryEntry({
    required this.id,
    required this.maxCount,
    required this.count,
    this.item,
  });

  bool get unlocked => count > 0;

  /// Only meaningful for the armor groups.
  ArmorSource get armorSource => armorSet(id).source;

  LegendaryGroup get group {
    final item = this.item;
    return switch (item?.type) {
      'Weapon' => LegendaryGroup.weapons,
      'Armor' => switch (item!.details.weightClass) {
        'Heavy' => LegendaryGroup.heavyArmor,
        'Medium' => LegendaryGroup.mediumArmor,
        'Light' => LegendaryGroup.lightArmor,
        _ => LegendaryGroup.other,
      },
      'Back' => LegendaryGroup.backItems,
      'Trinket' => LegendaryGroup.trinkets,
      'UpgradeComponent' || 'Relic' => LegendaryGroup.upgrades,
      _ => LegendaryGroup.other,
    };
  }
}

class LegendaryArmory {
  static const _armorSlots = [
    'Helm',
    'Shoulders',
    'Coat',
    'Gloves',
    'Leggings',
    'Boots',
    'HelmAquatic',
  ];

  /// Non-empty groups only, in display order.
  final Map<LegendaryGroup, List<LegendaryEntry>> groups;

  LegendaryArmory._(this.groups);

  factory LegendaryArmory(List<LegendaryEntry> entries) {
    final sorted = [...entries]..sort(_compare);
    return LegendaryArmory._({
      for (final group in LegendaryGroup.values)
        if (sorted.any((entry) => entry.group == group))
          group: sorted.where((entry) => entry.group == group).toList(),
    });
  }

  Iterable<LegendaryEntry> get entries => groups.values.expand((list) => list);

  bool get missingDetails => entries.any((entry) => entry.item == null);

  static int _compare(LegendaryEntry a, LegendaryEntry b) {
    final setA = armorSet(a.id);
    final setB = armorSet(b.id);
    var result = setA.source.index.compareTo(setB.source.index);
    if (result == 0) result = setA.tier.compareTo(setB.tier);
    if (result == 0) result = _slot(a).compareTo(_slot(b));
    if (result == 0) {
      result = (a.item?.name ?? '').compareTo(b.item?.name ?? '');
    }
    return result != 0 ? result : a.id.compareTo(b.id);
  }

  // Armor is ordered head to toe, other items by their subtype.
  static String _slot(LegendaryEntry entry) {
    final type = entry.item?.details.type ?? '';
    final slot = _armorSlots.indexOf(type);
    return slot < 0 ? type : '$slot';
  }
}
