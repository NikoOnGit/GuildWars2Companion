import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:guildwars2_companion/features/bank/models/bank_data.dart';
import 'package:guildwars2_companion/features/bank/models/material_category.dart';
import 'package:guildwars2_companion/features/bank/repositories/bank.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';

part 'bank_event.dart';
part 'bank_state.dart';

class BankBloc extends Bloc<BankEvent, BankState> {
  final BankRepository bankRepository;
  final BuildRepository buildRepository;

  bool _loadBank = false;
  bool _loadBuilds = false;

  BankBloc({required this.bankRepository, required this.buildRepository})
    : super(LoadingBankState()) {
    on<LoadBankEvent>(
      _load,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _load(LoadBankEvent event, Emitter<BankState> emit) async {
    final loadBank = event.loadBank ?? _loadBank;
    final loadBuilds = event.loadBuilds ?? _loadBuilds;
    _loadBank = loadBank;
    _loadBuilds = loadBuilds;

    emit(LoadingBankState());
    try {
      final results = await Future.wait<Object?>([
        loadBank
            ? _loadSection('bank', bankRepository.getBankData)
            : Future<BankData?>.value(),
        loadBuilds
            ? _loadSection('build storage', buildRepository.getBuildStorage)
            : Future<List<Build>?>.value(),
      ]);
      final bankData = results[0] as BankData?;
      final builds = results[1] as List<Build>?;

      emit(
        LoadedBankState(
          bank: bankData?.bank,
          inventory: bankData?.inventory,
          materialCategories: bankData?.materialCategories,
          builds: builds,
          bankRequested: loadBank,
          buildsRequested: loadBuilds,
          metadataIncomplete: bankData?.metadataIncomplete ?? false,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorBankState());
    }
  }

  Future<T?> _loadSection<T>(String section, Future<T> Function() load) async {
    try {
      return await load();
    } on DioException catch (error, stackTrace) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown) {
        rethrow;
      }
      debugPrint('$section unavailable: ${error.type.name}');
      addError(error, stackTrace);
    } catch (error, stackTrace) {
      debugPrint('$section unavailable: ${error.runtimeType}');
      addError(error, stackTrace);
    }
    return null;
  }
}
