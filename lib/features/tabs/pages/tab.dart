import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/features/permissions/repositories/permission.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/widgets/layout.dart';
import 'package:guildwars2_companion/features/changelog/widgets/changelog.dart';
import 'package:guildwars2_companion/features/tabs/bloc/tab_bloc.dart';
import 'package:guildwars2_companion/features/tabs/models/tab.dart';
import 'package:guildwars2_companion/features/tabs/widgets/bubble_navigation_bar.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class TabPage extends StatefulWidget {
  @override
  State<TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<TabPage> {
  @override
  void initState() {
    super.initState();
    final state = context.read<AccountBloc>().state;
    if (state is AuthenticatedState) {
      context.read<PermissionRepository>().loadBlocsWithPermissions(
        context: context,
        permissions: state.tokenInfo.permissions,
      );
      context.read<TabBloc>().add(
        SetAvailableTabsEvent(permissions: state.tokenInfo.permissions),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        TabState tabState = BlocProvider.of<TabBloc>(context).state;

        if (tabState is TabInitializedState && tabState.index != 0) {
          BlocProvider.of<TabBloc>(context).add(SelectTabEvent(0));
          return false;
        }

        return true;
      },
      child: BlocBuilder<AccountBloc, AccountState>(
        buildWhen: (previous, current) =>
            current is LoadingAccountState || current is AuthenticatedState,
        builder: (BuildContext context, state) {
          if (state is UnauthenticatedState) {
            return Scaffold(
              body: TokenLayout(
                child: Center(
                  child: CompanionError(
                    title: 'the account',
                    onTryAgain: () async => BlocProvider.of<AccountBloc>(
                      context,
                    ).add(SetupAccountEvent()),
                  ),
                ),
              ),
            );
          }

          return BlocBuilder<TabBloc, TabState>(
            buildWhen: (_, curr) => curr is TabInitializedState,
            builder: (context, tabState) {
              if (state is AuthenticatedState &&
                  tabState is TabInitializedState) {
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    systemNavigationBarColor: Theme.of(
                      context,
                    ).scaffoldBackgroundColor,
                    systemNavigationBarIconBrightness:
                        Theme.of(context).brightness == Brightness.dark
                        ? Brightness.light
                        : Brightness.dark,
                  ),
                  child: Stack(
                    children: <Widget>[
                      _TabLayout(tabs: tabState.tabs, index: tabState.index),
                      ChangelogPopup(),
                    ],
                  ),
                );
              }

              return Scaffold(
                body: TokenLayout(
                  darkThemeTitle: null,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            'Loading account information',
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _TabLayout extends StatelessWidget {
  final int index;
  final List<TabEntry> tabs;

  _TabLayout({required this.index, required this.tabs});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(
        children: tabs.map((t) => t.widget).toList(),
        index: index,
      ),
      bottomNavigationBar: BubbleNavigationBar(
        tabs: tabs,
        currentIndex: index,
        localizeTitle: (title) => switch (title) {
          'Home' => strings.home,
          'Characters' => strings.characters,
          'Bank' => strings.bank,
          'Trading' => strings.trading,
          'Progression' => strings.progression,
          _ => title,
        },
        onTap: (index) =>
            BlocProvider.of<TabBloc>(context).add(SelectTabEvent(index)),
      ),
    );
  }
}
