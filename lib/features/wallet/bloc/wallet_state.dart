import 'package:guildwars2_companion/features/wallet/models/currency.dart';
import 'package:meta/meta.dart';

@immutable
abstract class WalletState {}

class LoadingWalletState extends WalletState {}

class LoadedWalletState extends WalletState {
  final List<Currency> currencies;
  final bool metadataIncomplete;

  LoadedWalletState(this.currencies, {this.metadataIncomplete = false});
}

class ErrorWalletState extends WalletState {}
