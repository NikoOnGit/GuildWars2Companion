import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/tabs/bloc/tab_bloc.dart';
import 'package:guildwars2_companion/features/tabs/repositories/tab.dart';
import 'package:guildwars2_companion/features/tabs/services/tab.dart';

void main() {
  test('tab events initialize, select and reset navigation', () async {
    final bloc = TabBloc(
      tabRepository: TabRepository(tabService: TabService()),
    );
    addTearDown(bloc.close);

    final initialized = bloc.stream.firstWhere(
      (state) => state is TabInitializedState,
    );
    bloc.add(SetAvailableTabsEvent(permissions: ['characters']));
    final initialState = await initialized as TabInitializedState;
    expect(initialState.tabs.map((tab) => tab.title), [
      'Home',
      'Characters',
      'Progression',
    ]);
    expect(initialState.index, 0);

    final selected = bloc.stream.firstWhere(
      (state) => state is TabInitializedState && state.index == 1,
    );
    bloc.add(SelectTabEvent(1));
    expect((await selected as TabInitializedState).index, 1);

    final reset = bloc.stream.firstWhere((state) => state is TabInitialing);
    bloc.add(ResetTabsEvent());
    expect(await reset, isA<TabInitialing>());

    final reinitialized = bloc.stream.firstWhere(
      (state) => state is TabInitializedState,
    );
    bloc.add(SetAvailableTabsEvent(permissions: ['characters']));
    expect((await reinitialized as TabInitializedState).index, 0);

    final reselected = bloc.stream.firstWhere(
      (state) => state is TabInitializedState && state.index == 2,
    );
    bloc.add(SelectTabEvent(2));
    await reselected;
    final restricted = bloc.stream.firstWhere(
      (state) => state is TabInitializedState && state.index == 0,
    );
    bloc.add(SetAvailableTabsEvent(permissions: []));
    expect(
      (await restricted as TabInitializedState).tabs.map((tab) => tab.title),
      ['Home', 'Progression'],
    );
  });
}
