import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/farm_tracking/models/farm_snapshot.dart';
import 'package:guildwars2_companion/features/farm_tracking/repositories/farm_tracking.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';

class FarmTrackingState {
  final FarmSnapshot? start;
  final FarmSnapshot? end;
  final FarmComparison? comparison;
  final Map<int, Item> items;
  final bool busy;

  /// The last attempt could not read any source; earlier data is kept.
  final bool failed;

  const FarmTrackingState({
    this.start,
    this.end,
    this.comparison,
    this.items = const {},
    this.busy = false,
    this.failed = false,
  });

  FarmTrackingState _with({bool busy = false, bool failed = false}) =>
      FarmTrackingState(
        start: start,
        end: end,
        comparison: comparison,
        items: items,
        busy: busy,
        failed: failed,
      );
}

/// Holds one in-memory farming session for the signed-in account.
class FarmTrackingCubit extends Cubit<FarmTrackingState> {
  final FarmTrackingRepository repository;

  FarmTrackingCubit({required this.repository})
    : super(const FarmTrackingState());

  /// Takes the baseline, or compares against it if one already exists.
  Future<void> takeSnapshot(List<String> permissions) async {
    if (state.busy) return;
    emit(state._with(busy: true));

    final snapshot = await repository.takeSnapshot(permissions);
    if (isClosed) return;
    if (snapshot.counts.isEmpty) {
      emit(state._with(failed: true));
      return;
    }

    final start = state.start;
    if (start == null) {
      emit(FarmTrackingState(start: snapshot));
      return;
    }

    final comparison = FarmComparison.between(start, snapshot);
    final items = await repository.getItems([
      for (final change in comparison.changes) change.id,
    ]);
    if (isClosed) return;
    emit(
      FarmTrackingState(
        start: start,
        end: snapshot,
        comparison: comparison,
        items: items,
      ),
    );
  }

  void reset() {
    if (!state.busy) emit(const FarmTrackingState());
  }
}
