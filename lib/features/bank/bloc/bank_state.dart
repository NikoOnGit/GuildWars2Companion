part of 'bank_bloc.dart';

@immutable
abstract class BankState {}

class LoadingBankState extends BankState {}

class LoadedBankState extends BankState {
  final List<InventoryItem>? bank;
  final List<InventoryItem>? inventory;
  final List<MaterialCategory>? materialCategories;
  final List<Build>? builds;
  final bool bankRequested;
  final bool buildsRequested;
  final bool metadataIncomplete;

  LoadedBankState({
    this.bank,
    this.inventory,
    this.materialCategories,
    this.builds,
    this.bankRequested = false,
    this.buildsRequested = false,
    this.metadataIncomplete = false,
  });
}

class ErrorBankState extends BankState {}
