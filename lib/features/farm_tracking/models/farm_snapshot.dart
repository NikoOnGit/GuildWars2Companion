import 'package:guildwars2_companion/features/item_search/models/item_search.dart';

/// Item counts per source and wallet balances at one moment. A source that could
/// not be read has no entry, which is different from being empty. The same goes
/// for a null [wallet].
class FarmSnapshot {
  final DateTime takenAt;
  final Map<SearchSource, Map<int, int>> counts;
  final Map<int, int>? wallet;

  FarmSnapshot({required this.takenAt, required this.counts, this.wallet});

  bool get isEmpty => counts.isEmpty && wallet == null;
}

class FarmChange {
  final int id;
  final int amount;

  FarmChange(this.id, this.amount);
}

/// Net difference over what both snapshots could read.
class FarmComparison {
  final List<FarmChange> changes;
  final List<FarmChange> currencyChanges;
  final Set<SearchSource> compared;
  final bool walletCompared;

  FarmComparison._(
    this.changes,
    this.currencyChanges,
    this.compared,
    this.walletCompared,
  );

  Set<SearchSource> get notCompared =>
      SearchSource.values.toSet().difference(compared);

  factory FarmComparison.between(FarmSnapshot start, FarmSnapshot end) {
    final compared = start.counts.keys.toSet().intersection(
      end.counts.keys.toSet(),
    );
    final startWallet = start.wallet;
    final endWallet = end.wallet;
    final walletCompared = startWallet != null && endWallet != null;

    return FarmComparison._(
      _difference(
        [for (final source in compared) start.counts[source]!],
        [for (final source in compared) end.counts[source]!],
      ),
      walletCompared ? _difference([startWallet], [endWallet]) : [],
      compared,
      walletCompared,
    );
  }

  static List<FarmChange> _difference(
    List<Map<int, int>> start,
    List<Map<int, int>> end,
  ) {
    final totals = <int, int>{};
    for (final counts in end) {
      counts.forEach(
        (id, count) =>
            totals.update(id, (total) => total + count, ifAbsent: () => count),
      );
    }
    for (final counts in start) {
      counts.forEach(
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
    return changes;
  }
}
