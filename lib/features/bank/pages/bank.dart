import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/utils/guild_wars_icons.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/features/bank/pages/build_selection.dart';
import 'package:guildwars2_companion/features/bank/pages/generic_bank.dart';
import 'package:guildwars2_companion/features/bank/pages/material.dart';
import 'package:guildwars2_companion/features/farm_tracking/pages/farm_tracking.dart';
import 'package:guildwars2_companion/features/item_search/pages/item_search.dart';
import 'package:guildwars2_companion/features/legendary_armory/pages/legendary_armory.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class BankPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.indigo,
      child: Scaffold(
        appBar: CompanionAppBar(title: strings.bank, color: Colors.indigo),
        body: BlocBuilder<BankBloc, BankState>(
          builder: (context, state) {
            if (state is ErrorBankState) {
              return Center(
                child: CompanionError(
                  title: 'the bank',
                  localizedMessage: strings.errorLoadingBank,
                  onTryAgain: () =>
                      BlocProvider.of<BankBloc>(context).add(LoadBankEvent()),
                ),
              );
            }

            if (state is LoadedBankState) {
              return RefreshIndicator(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                color: Theme.of(context).cardColor,
                onRefresh: () async {
                  BlocProvider.of<BankBloc>(context).add(LoadBankEvent());
                  await Future.delayed(Duration(milliseconds: 200), () {});
                },
                child: CompanionListView(
                  children: <Widget>[
                    if (state.bankRequested)
                      CompanionButton(
                        color: Colors.teal,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const ItemSearchPage(),
                            ),
                          );
                        },
                        title: strings.searchItems,
                        leading: FaIcon(
                          FontAwesomeIcons.magnifyingGlass,
                          size: 36.0,
                          color: Colors.white,
                        ),
                      ),
                    if (state.bankRequested)
                      CompanionButton(
                        color: Colors.brown,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const FarmTrackingPage(),
                            ),
                          );
                        },
                        title: strings.farmTracking,
                        leading: FaIcon(
                          FontAwesomeIcons.wheatAwn,
                          size: 36.0,
                          color: Colors.white,
                        ),
                      ),
                    if (state.bankRequested)
                      CompanionButton(
                        color: Colors.green,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  GenericBankPage(BankType.BANK),
                            ),
                          );
                        },
                        title: strings.bank,
                        leading: FaIcon(
                          FontAwesomeIcons.archive,
                          size: 36.0,
                          color: Colors.white,
                        ),
                      ),
                    if (state.bankRequested)
                      CompanionButton(
                        color: Colors.deepOrange,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => MaterialBankPage(),
                            ),
                          );
                        },
                        title: strings.materials,
                        leading: FaIcon(
                          FontAwesomeIcons.th,
                          size: 36.0,
                          color: Colors.white,
                        ),
                      ),
                    if (state.bankRequested)
                      CompanionButton(
                        color: Colors.blue,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  GenericBankPage(BankType.INVENTORY),
                            ),
                          );
                        },
                        title: strings.sharedInventory,
                        leading: Icon(
                          GuildWarsIcons.inventory,
                          size: 48.0,
                          color: Colors.white,
                        ),
                      ),
                    if (state.bankRequested)
                      CompanionButton(
                        color: Colors.deepPurple,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const LegendaryArmoryPage(),
                            ),
                          );
                        },
                        title: strings.legendaryArmory,
                        leading: FaIcon(
                          FontAwesomeIcons.crown,
                          size: 36.0,
                          color: Colors.white,
                        ),
                      ),
                    if (state.buildsRequested)
                      CompanionButton(
                        color: Colors.purple,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => BankBuildSelectionPage(),
                            ),
                          );
                        },
                        title: strings.buildStorage,
                        leading: FaIcon(
                          FontAwesomeIcons.hammer,
                          size: 36.0,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              );
            }

            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
