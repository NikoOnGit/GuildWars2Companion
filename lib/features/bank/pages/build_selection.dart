import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/features/build/pages/build.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class BankBuildSelectionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.purple,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: strings.buildStorage,
          color: Colors.purple,
        ),
        body: BlocBuilder<BankBloc, BankState>(
          builder: (context, state) {
            if (state is ErrorBankState) {
              return Center(
                child: CompanionError(
                  title: 'the build storage',
                  localizedMessage: strings.errorLoadingBuildStorage,
                  onTryAgain: () =>
                      BlocProvider.of<BankBloc>(context).add(LoadBankEvent()),
                ),
              );
            }

            if (state is LoadedBankState) {
              final builds = state.builds;
              if (builds == null) {
                return Center(
                  child: CompanionError(
                    title: 'the build storage',
                    localizedMessage: strings.errorLoadingBuildStorage,
                    onTryAgain: () =>
                        context.read<BankBloc>().add(LoadBankEvent()),
                  ),
                );
              }
              return RefreshIndicator(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                color: Theme.of(context).cardColor,
                onRefresh: () async {
                  BlocProvider.of<BankBloc>(context).add(LoadBankEvent());
                  await Future.delayed(Duration(milliseconds: 200), () {});
                },
                child: CompanionListView(
                  children: [
                    if (builds.any((build) => build.metadataIncomplete))
                      Card(
                        child: Column(
                          children: [
                            Text(strings.buildDetailsUnavailable),
                            TextButton(
                              onPressed: () =>
                                  context.read<BankBloc>().add(LoadBankEvent()),
                              child: Text(strings.retryBuildDetails),
                            ),
                          ],
                        ),
                      ),
                    ...builds
                        .map(
                          (b) => CompanionButton(
                            color: GuildWarsUtil.getProfessionColor(
                              b.profession,
                            ),
                            title: b.name.isNotEmpty
                                ? b.name
                                : strings.unnamedBuild,
                            height: 80,
                            subtitleWidgets: [
                              if (b.metadataIncomplete)
                                Text(
                                  strings.detailsUnavailable,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                            onTap: b.metadataIncomplete
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => BuildPage(b),
                                    ),
                                  ),
                            leading: ColorFiltered(
                              child: Image.asset(
                                Assets.getProfessionAsset(b.profession),
                                width: 48,
                                height: 48,
                              ),
                              colorFilter: ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcATop,
                              ),
                            ),
                          ),
                        )
                        .toList(),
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
