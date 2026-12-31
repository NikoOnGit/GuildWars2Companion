/// Where a legendary armor piece is earned, in display order.
enum ArmorSource { raids, wvw, pvp, openWorld, fractals, other }

/// The API has no source field and item names are localized, so armor is
/// mapped by item ID. Unlisted IDs, such as future armor, are [ArmorSource.other].
///
/// Each inner list is one tier or set family, ordered from first to last.
const _armorSets = <ArmorSource, List<List<int>>>{
  ArmorSource.raids: [
    // Perfected Envoy
    [
      80205, 80254, 80277, 80384, 80435, 80557, //
      80111, 80131, 80190, 80248, 80356, 80399, //
      80145, 80161, 80252, 80281, 80296, 80578,
    ],
  ],
  ArmorSource.wvw: [
    // Triumphant Hero's
    [
      82196, 82456, 82801, 82963, 83394, 84176, //
      82173, 82902, 83036, 83289, 83497, 84629, //
      82093, 82437, 82903, 82994, 84110, 84578,
    ],
    // Mistforged and Sublime Mistforged Triumphant Hero's
    [
      82348, 83094, 83702, 84181, 84301, 84481, //
      82109, 82502, 82925, 83308, 83482, 84508, //
      82102, 82180, 82552, 83087, 83699, 83862,
    ],
  ],
  ArmorSource.pvp: [
    // Glorious Hero's
    [
      82334, 82410, 82698, 83957, 84561, 84748, //
      82423, 83729, 84341, 84427, 84461, 84723, //
      82098, 82268, 82272, 82401, 83240, 83676,
    ],
    // Ardent Glorious
    [
      82465, 83127, 83323, 83348, 83921, 84655, //
      82519, 83113, 83162, 83595, 84546, 84633, //
      82214, 82245, 82512, 82670, 83929, 84643,
    ],
    // Mistforged Glorious Hero's
    [
      89093, 89117, 89152, 89209, 89252, 89266, //
      89101, 89158, 89167, 89174, 89245, 89260, //
      89094, 89126, 89134, 89183, 89234, 89235,
    ],
  ],
  ArmorSource.openWorld: [
    // Obsidian
    [
      101460, 101521, 101544, 101551, 101568, 101609, //
      101462, 101499, 101501, 101516, 101535, 101536, //
      101556, 101570, 101579, 101602, 101614, 101645,
    ],
    // Selachimorpha aquatic helms
    [106178, 105921, 106658],
  ],
  ArmorSource.fractals: [
    // Eikasia
    [105171, 105317, 105293],
  ],
};

final _sourceByItem = {
  for (final MapEntry(key: source, value: tiers) in _armorSets.entries)
    for (final (tier, ids) in tiers.indexed)
      for (final id in ids) id: (source: source, tier: tier),
};

({ArmorSource source, int tier}) armorSet(int itemId) =>
    _sourceByItem[itemId] ?? (source: ArmorSource.other, tier: 0);
