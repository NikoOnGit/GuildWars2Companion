import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/farm_tracking/models/farm_snapshot.dart';
import 'package:guildwars2_companion/features/farm_tracking/repositories/farm_tracking.dart';
import 'package:guildwars2_companion/features/farm_tracking/services/farm_session.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/wallet/models/currency.dart';

class FarmTrackingState {
  final FarmSnapshot? start;
  final FarmSnapshot? end;
  final FarmComparison? comparison;
  final Map<int, Item> items;
  final Map<int, Currency> currencies;
  final bool busy;

  /// The last attempt could not read any source; earlier data is kept.
  final bool failed;

  const FarmTrackingState({
    this.start,
    this.end,
    this.comparison,
    this.items = const {},
    this.currencies = const {},
    this.busy = false,
    this.failed = false,
  });

  FarmTrackingState _with({bool busy = false, bool failed = false}) =>
      FarmTrackingState(
        start: start,
        end: end,
        comparison: comparison,
        items: items,
        currencies: currencies,
        busy: busy,
        failed: failed,
      );
}

/// Holds the farming session of the signed-in account and saves it on change.
class FarmTrackingCubit extends Cubit<FarmTrackingState> {
  final FarmTrackingRepository repository;
  final FarmSessionService sessions;
  final String? accountId;
  final String? accountName;

  FarmTrackingCubit({
    required this.repository,
    required this.sessions,
    required this.accountId,
    required this.accountName,
  }) : super(FarmTrackingState(busy: accountId != null)) {
    if (accountId != null) _restore(accountId!);
  }

  Future<void> _restore(String accountId) async {
    final session = await sessions.load(accountId);
    if (isClosed) return;
    if (session == null) {
      emit(const FarmTrackingState());
      return;
    }
    await _show(session.start, session.end);
  }

  Future<void> _show(FarmSnapshot start, FarmSnapshot? end) async {
    if (end == null) {
      emit(FarmTrackingState(start: start));
      return;
    }
    final comparison = FarmComparison.between(start, end);
    final (items, currencies) = await (
      repository.getItems([for (final change in comparison.changes) change.id]),
      repository.getCurrencies([
        for (final change in comparison.currencyChanges) change.id,
      ]),
    ).wait;
    if (isClosed) return;
    emit(
      FarmTrackingState(
        start: start,
        end: end,
        comparison: comparison,
        items: items,
        currencies: currencies,
      ),
    );
  }

  /// Takes the baseline, or compares against it if one already exists.
  Future<void> takeSnapshot(List<String> permissions) async {
    if (state.busy) return;
    emit(state._with(busy: true));

    final snapshot = await repository.takeSnapshot(permissions);
    // A closed cubit means the account changed, so nothing may be saved.
    if (isClosed) return;
    if (snapshot.isEmpty) {
      emit(state._with(failed: true));
      return;
    }

    final start = state.start ?? snapshot;
    final end = state.start == null ? null : snapshot;
    final id = accountId;
    final name = accountName;
    if (id != null && name != null) {
      await sessions.save(id, name, (start: start, end: end));
    }
    if (isClosed) return;
    await _show(start, end);
  }

  void reset() {
    if (state.busy) return;
    emit(const FarmTrackingState());
    final id = accountId;
    if (id != null) sessions.delete(id);
  }
}
