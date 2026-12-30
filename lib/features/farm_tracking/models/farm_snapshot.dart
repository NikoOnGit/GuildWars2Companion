import 'package:guildwars2_companion/features/item_search/models/item_search.dart';

/// Item counts per source at one moment. A source that could not be read has no
/// entry, which is different from being empty.
class FarmSnapshot {
  final DateTime takenAt;
  final Map<SearchSource, Map<int, int>> counts;

  FarmSnapshot({required this.takenAt, required this.counts});
}

class FarmChange {
  final int id;
  final int amount;

  FarmChange(this.id, this.amount);
}

/// Net difference over the sources that both snapshots could read.
class FarmComparison {
  final List<FarmChange> changes;
  final Set<SearchSource> compared;

  FarmComparison._(this.changes, this.compared);

  Set<SearchSource> get notCompared =>
      SearchSource.values.toSet().difference(compared);

  factory FarmComparison.between(FarmSnapshot start, FarmSnapshot end) {
    final compared = start.counts.keys.toSet().intersection(
      end.counts.keys.toSet(),
    );
    final totals = <int, int>{};
    for (final source in compared) {
      end.counts[source]!.forEach(
        (id, count) =>
            totals.update(id, (total) => total + count, ifAbsent: () => count),
      );
      start.counts[source]!.forEach(
        (id, count) =>
            totals.update(id, (total) => total - count, ifAbsent: () => -count),
      );
    }
    final changes = [
      for (final MapEntry(key: id, value: amount) in totals.entries)
        if (amount != 0) FarmChange(id, amount),
    ];
    // Gains first, then losses, each with the largest change on top.
    changes.sort((a, b) {
      if ((a.amount > 0) != (b.amount > 0)) return a.amount > 0 ? -1 : 1;
      final size = b.amount.abs().compareTo(a.amount.abs());
      return size != 0 ? size : a.id.compareTo(b.id);
    });
    return FarmComparison._(changes, compared);
  }
}
