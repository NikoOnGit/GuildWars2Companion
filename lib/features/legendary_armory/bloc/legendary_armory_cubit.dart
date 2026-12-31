import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/features/legendary_armory/models/legendary_armory.dart';
import 'package:guildwars2_companion/features/legendary_armory/repositories/legendary_armory.dart';

sealed class LegendaryArmoryState {}

class LoadingLegendaryArmoryState extends LegendaryArmoryState {}

class LoadedLegendaryArmoryState extends LegendaryArmoryState {
  final LegendaryArmory armory;

  LoadedLegendaryArmoryState(this.armory);
}

class ErrorLegendaryArmoryState extends LegendaryArmoryState {}

class LegendaryArmoryCubit extends Cubit<LegendaryArmoryState> {
  final LegendaryArmoryRepository repository;

  LegendaryArmoryCubit({required this.repository})
    : super(LoadingLegendaryArmoryState());

  Future<void> load() async {
    // A refresh keeps showing the current armory until the new one arrives.
    if (state is ErrorLegendaryArmoryState) {
      emit(LoadingLegendaryArmoryState());
    }
    try {
      final armory = await repository.getArmory();
      if (!isClosed) emit(LoadedLegendaryArmoryState(armory));
    } catch (error) {
      debugPrint('Legendary armory failed: ${error.runtimeType}');
      if (!isClosed) emit(ErrorLegendaryArmoryState());
    }
  }
}
