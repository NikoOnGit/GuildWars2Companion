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

class BankBuildSelectionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.purple,
      child: Scaffold(
        appBar: CompanionAppBar(title: 'Build storage', color: Colors.purple),
        body: BlocBuilder<BankBloc, BankState>(
          builder: (context, state) {
            if (state is ErrorBankState) {
              return Center(
                child: CompanionError(
                  title: 'the build storage',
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
                            const Text('Some build details are unavailable.'),
                            TextButton(
                              onPressed: () =>
                                  context.read<BankBloc>().add(LoadBankEvent()),
                              child: const Text('Retry build details'),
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
                                : 'Nameless build',
                            height: 64,
                            subtitles: [
                              if (b.metadataIncomplete) 'Details unavailable',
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
