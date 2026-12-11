import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/daily.dart';
import 'package:guildwars2_companion/features/achievement/widgets/achievement_button.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';
import 'package:guildwars2_companion/features/achievement/widgets/unavailable_card.dart';

class DailiesPage extends StatefulWidget {
  final String category;

  DailiesPage(this.category);

  @override
  State<DailiesPage> createState() => _DailiesPageState();
}

class _DailiesPageState extends State<DailiesPage> with WidgetsBindingObserver {
  Timer? _resetTimer;
  bool _includeProgress = false;
  String get category => widget.category;

  @override
  void initState() {
    super.initState();
    if (category == 'Fractals') {
      final state = context.read<AchievementBloc>().state;
      if (state is LoadedAchievementsState) {
        _includeProgress = state.includesProgress;
      }
      WidgetsBinding.instance.addObserver(this);
      _scheduleReset();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refresh();
      });
    }
  }

  void _refresh() {
    final bloc = context.read<AchievementBloc>();
    final state = bloc.state;
    if (state is LoadedAchievementsState) {
      _includeProgress = state.includesProgress;
    } else if (state is ErrorAchievementsState) {
      _includeProgress = state.includesProgress;
    }
    bloc.add(LoadAchievementsEvent(includeProgress: _includeProgress));
  }

  void _scheduleReset() {
    _resetTimer?.cancel();
    final now = DateTime.now().toUtc();
    final reset = DateTime.utc(now.year, now.month, now.day + 1);
    _resetTimer = Timer(reset.difference(now), () {
      if (!mounted) return;
      _refresh();
      _scheduleReset();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && category == 'Fractals') {
      _scheduleReset();
      _refresh();
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    if (category == 'Fractals') WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabBackground = Theme.of(context).brightness == Brightness.light
        ? _getColor()
        : Theme.of(context).cardColor;
    // Choose the higher-contrast foreground for the tab background.
    final tabForeground = tabBackground.computeLuminance() > 0.179
        ? Colors.black
        : Colors.white;

    return CompanionAccent(
      lightColor: _getColor(),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: CompanionAppBar(
            title: '$category Dailies',
            color: _getColor(),
            elevation: 0.0,
          ),
          body: Column(
            children: <Widget>[
              Material(
                color: tabBackground,
                elevation: Theme.of(context).brightness == Brightness.light
                    ? 4.0
                    : 0.0,
                child: TabBar(
                  labelColor: tabForeground,
                  unselectedLabelColor: tabForeground,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.normal,
                  ),
                  indicatorColor: tabForeground,
                  tabs: [
                    Tab(child: Text('Today', style: TextStyle(fontSize: 16.0))),
                    Tab(
                      child: Text('Tomorrow', style: TextStyle(fontSize: 16.0)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<AchievementBloc, AchievementState>(
                  builder: (context, state) {
                    if (state is ErrorAchievementsState) {
                      return Center(
                        child: CompanionError(
                          title: 'the achievements',
                          onTryAgain: () =>
                              BlocProvider.of<AchievementBloc>(context).add(
                                LoadAchievementsEvent(
                                  includeProgress: state.includesProgress,
                                ),
                              ),
                        ),
                      );
                    }

                    if (state is LoadedAchievementsState) {
                      if (state.achievementStatus ==
                          ProgressionDataStatus.loading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state.achievementStatus ==
                          ProgressionDataStatus.unavailable) {
                        return const Center(
                          child: ProgressionUnavailable(masteries: false),
                        );
                      }
                      return Column(
                        children: <Widget>[
                          if (category != 'Fractals' &&
                              state.achievementProgressUnavailable)
                            const AchievementUnavailableCard(
                              message: 'Achievement progress is unavailable.',
                            ),
                          Expanded(
                            child: TabBarView(
                              children: <Widget>[
                                _DailyTab(
                                  category: category,
                                  dailies: category == 'Fractals'
                                      ? state.fractalDailies?.today
                                      : _getDailies(state.dailies),
                                  prefix: 'today',
                                  includeProgression: state.includesProgress,
                                ),
                                _DailyTab(
                                  category: category,
                                  dailies: category == 'Fractals'
                                      ? state.fractalDailies?.tomorrow
                                      : _getDailies(state.dailiesTomorrow),
                                  prefix: 'tomorrow',
                                  includeProgression: state.includesProgress,
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }

                    return Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColor() {
    switch (category) {
      case 'PvE':
        return Colors.green.shade600;
      case 'PvP':
        return Colors.blue;
      case 'WvW':
        return Colors.red.shade600;
      case 'Fractals':
        return Colors.deepPurple;
      default:
        return Colors.blueGrey;
    }
  }

  List<Daily>? _getDailies(DailyGroup? group) {
    if (group == null) return null;
    switch (category) {
      case 'PvE':
        return group.pve;
      case 'PvP':
        return group.pvp;
      case 'WvW':
        return group.wvw;
      case 'Fractals':
        return group.fractals;
      default:
        return [];
    }
  }
}

class _DailyTab extends StatelessWidget {
  final String category;
  final List<Daily>? dailies;
  final String prefix;
  final bool includeProgression;

  _DailyTab({
    required this.category,
    required this.dailies,
    required this.prefix,
    required this.includeProgression,
  });

  @override
  Widget build(BuildContext context) {
    final dailies = this.dailies;
    if (dailies == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              category == 'Fractals'
                  ? 'Fractal daily data for $prefix is unavailable.'
                  : 'Legacy daily data for $prefix is unavailable.',
            ),
            TextButton(
              onPressed: () => BlocProvider.of<AchievementBloc>(
                context,
              ).add(LoadAchievementsEvent(includeProgress: includeProgression)),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (dailies.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No $category dailies returned for $prefix.'),
            TextButton(
              onPressed: () => context.read<AchievementBloc>().add(
                LoadAchievementsEvent(includeProgress: includeProgression),
              ),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      backgroundColor: Theme.of(context).colorScheme.secondary,
      color: Theme.of(context).cardColor,
      onRefresh: () async {
        BlocProvider.of<AchievementBloc>(
          context,
        ).add(LoadAchievementsEvent(includeProgress: includeProgression));
        await Future.delayed(Duration(milliseconds: 200), () {});
      },
      child: CompanionListView(
        children: [
          if (category == 'Fractals')
            const ListTile(
              title: Text('Completion status is not shown.'),
              subtitle: Text('Fractal dailies reset at 00:00 UTC.'),
            ),
          if (dailies.any((daily) => daily.achievementInfo == null))
            const AchievementUnavailableCard(
              message: 'Some daily achievement details are unavailable.',
            ),
          ...dailies.map(
            (d) => d.achievementInfo == null
                ? ListTile(title: Text('Achievement ${d.id} unavailable'))
                : AchievementButton(
                    achievement: d.achievementInfo!,
                    hero: '$prefix ${d.id} ${dailies.indexOf(d)}',
                    includeProgression:
                        category != 'Fractals' && includeProgression,
                    levels: d.level == null
                        ? null
                        : d.level!.min == 80
                        ? 'Level 80'
                        : 'Level ${d.level!.min} - ${d.level!.max}',
                    categoryIcon: _getIcon(),
                  ),
          ),
        ],
      ),
    );
  }

  String _getIcon() {
    switch (category) {
      case 'PvE':
        return Assets.buttonHeaderPveAchievements;
      case 'PvP':
        return Assets.buttonHeaderPvpAchievements;
      case 'WvW':
        return Assets.buttonHeaderWvwAchievements;
      case 'Fractals':
        return Assets.buttonHeaderFractalAchievements;
      default:
        return Assets.buttonHeaderPveAchievements;
    }
  }
}
