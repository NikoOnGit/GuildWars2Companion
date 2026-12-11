import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/trading_post/models/trading_post_data.dart';
import 'package:guildwars2_companion/features/trading_post/repositories/trading_post.dart';
import './bloc.dart';

class TradingPostBloc extends Bloc<TradingPostEvent, TradingPostState> {
  final TradingPostRepository tradingPostRepository;
  TradingPostData? _tradingPostData;

  TradingPostBloc({required this.tradingPostRepository})
    : super(LoadingTradingPostState()) {
    on<TradingPostEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _onEvent(
    TradingPostEvent event,
    Emitter<TradingPostState> emit,
  ) async {
    if (event is LoadTradingPostEvent) {
      _tradingPostData = null;
      emit(LoadingTradingPostState());
      try {
        final data = await tradingPostRepository.getTradingPostData();
        _tradingPostData = data;
        emit(_loaded(data));
      } catch (error, stackTrace) {
        addError(error, stackTrace);
        emit(ErrorTradingPostState());
      }
    } else if (event is LoadTradingPostListingsEvent) {
      final data = _tradingPostData;
      if (data == null) {
        emit(ErrorTradingPostState());
        return;
      }
      final transactions = [
        ...data.buying,
        ...data.selling,
        ...data.bought,
        ...data.sold,
      ].where((transaction) => transaction.itemId == event.itemId).toList();
      if (transactions.isEmpty) {
        addError(
          StateError('Trading post item ${event.itemId} was not found.'),
        );
        emit(_loaded(data, hasError: true));
        return;
      }
      final transaction = transactions.first;
      transaction.loading = true;
      emit(_loaded(data));
      try {
        await tradingPostRepository.loadTradingPostListings(transaction);
        for (final entry in transactions) {
          entry.listing = transaction.listing;
          entry.loading = false;
        }
        emit(_loaded(data));
      } catch (error, stackTrace) {
        transaction.loading = false;
        addError(error, stackTrace);
        emit(_loaded(data, hasError: true));
      }
    }
  }

  LoadedTradingPostState _loaded(
    TradingPostData data, {
    bool hasError = false,
  }) {
    return LoadedTradingPostState(
      bought: data.bought,
      buying: data.buying,
      selling: data.selling,
      sold: data.sold,
      tradingPostDelivery: data.tradingPostDelivery,
      unavailableSections: data.unavailableSections,
      metadataIncomplete: data.metadataIncomplete,
      hasError: hasError,
    );
  }
}
