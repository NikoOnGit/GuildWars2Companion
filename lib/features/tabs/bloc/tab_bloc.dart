import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/tabs/models/tab.dart';
import 'package:guildwars2_companion/features/tabs/repositories/tab.dart';
import 'package:meta/meta.dart';

part 'tab_event.dart';
part 'tab_state.dart';

class TabBloc extends Bloc<TabEvent, TabState> {
  final TabRepository tabRepository;

  TabBloc({
    required this.tabRepository
  }) : super(TabInitialing()) {
    on<TabEvent>((event, emit) {
      if (event is ResetTabsEvent) {
        emit(TabInitialing());
      } else if (event is SetAvailableTabsEvent) {
        _tabs = tabRepository.getTabs(event.permissions);
        emit(getTabState());
      } else if (event is SelectTabEvent) {
        index = event.index;
        if (_tabs.isNotEmpty) {
          emit(getTabState());
        }
      }
    });
  }

  int index = 0;
  List<TabEntry> _tabs = [];

  TabInitializedState getTabState() => TabInitializedState(
    index: index,
    tabs: _tabs
  );
}
