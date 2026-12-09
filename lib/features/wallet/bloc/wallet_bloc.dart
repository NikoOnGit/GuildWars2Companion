import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/wallet/repositories/wallet.dart';
import './bloc.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final WalletRepository walletRepository;

  WalletBloc({required this.walletRepository}) : super(LoadingWalletState()) {
    on<LoadWalletEvent>((event, emit) async {
      try {
        emit(LoadingWalletState());
        final data = await walletRepository.getWallet();
        emit(
          LoadedWalletState(
            data.currencies,
            metadataIncomplete: data.metadataIncomplete,
          ),
        );
      } catch (error, stackTrace) {
        addError(error, stackTrace);
        emit(ErrorWalletState());
      }
    }, transformer: (events, mapper) => events.asyncExpand(mapper));
  }
}
