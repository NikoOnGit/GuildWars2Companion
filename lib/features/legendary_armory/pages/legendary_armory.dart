import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';
import 'package:guildwars2_companion/features/legendary_armory/bloc/legendary_armory_cubit.dart';
import 'package:guildwars2_companion/features/legendary_armory/models/armor_source.dart';
import 'package:guildwars2_companion/features/legendary_armory/models/legendary_armory.dart';
import 'package:guildwars2_companion/features/legendary_armory/repositories/legendary_armory.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LegendaryArmoryPage extends StatelessWidget {
  const LegendaryArmoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final account = context.read<AccountBloc>().state;
    final permissions = account is AuthenticatedState
        ? account.tokenInfo.permissions
        : const <String>[];
    final allowed =
        permissions.contains('inventories') && permissions.contains('unlocks');

    return CompanionAccent(
      lightColor: Colors.indigo,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: strings.legendaryArmory,
          color: Colors.indigo,
        ),
        body: allowed
            ? BlocProvider(
                create: (context) => LegendaryArmoryCubit(
                  repository: context.read<LegendaryArmoryRepository>(),
                )..load(),
                child: const LegendaryArmoryView(),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    strings.legendaryArmoryNoPermission,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
      ),
    );
  }
}

class LegendaryArmoryView extends StatelessWidget {
  const LegendaryArmoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocBuilder<LegendaryArmoryCubit, LegendaryArmoryState>(
      builder: (context, state) => switch (state) {
        LoadingLegendaryArmoryState() => const Center(
          child: CircularProgressIndicator(),
        ),
        ErrorLegendaryArmoryState() => Center(
          child: CompanionError(
            title: strings.legendaryArmory,
            localizedMessage: strings.errorLoadingLegendaryArmory,
            onTryAgain: () => context.read<LegendaryArmoryCubit>().load(),
          ),
        ),
        LoadedLegendaryArmoryState(:final armory) => RefreshIndicator(
          backgroundColor: Theme.of(context).colorScheme.secondary,
          color: Theme.of(context).cardColor,
          onRefresh: () => context.read<LegendaryArmoryCubit>().load(),
          child: _groups(context, armory),
        ),
      },
    );
  }

  Widget _groups(BuildContext context, LegendaryArmory armory) {
    final strings = AppLocalizations.of(context)!;
    final entries = armory.entries.toList();
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                Text(
                  strings.legendaryArmoryUnlocked(
                    entries.where((entry) => entry.unlocked).length,
                    entries.length,
                  ),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(strings.legendaryArmoryHint, textAlign: TextAlign.center),
                if (armory.missingDetails) ...[
                  const SizedBox(height: 8),
                  Text(
                    strings.legendaryArmoryMissingDetails,
                    textAlign: TextAlign.center,
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        context.read<LegendaryArmoryCubit>().load(),
                    child: Text(strings.tryAgain),
                  ),
                ],
              ],
            ),
          ),
        ),
        for (final MapEntry(key: group, value: items) in armory.groups.entries)
          SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    '${_groupName(strings, group)} '
                    '(${items.where((e) => e.unlocked).length}/${items.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              if (_isArmor(group))
                for (final source in ArmorSource.values)
                  ..._armorSource(
                    context,
                    source,
                    items.where((e) => e.armorSource == source).toList(),
                  )
              else
                _grid(items),
            ],
          ),
        SliverPadding(
          padding: clearBottomInset(context, const EdgeInsets.only(bottom: 16)),
        ),
      ],
    );
  }

  bool _isArmor(LegendaryGroup group) => switch (group) {
    LegendaryGroup.heavyArmor ||
    LegendaryGroup.mediumArmor ||
    LegendaryGroup.lightArmor => true,
    _ => false,
  };

  List<Widget> _armorSource(
    BuildContext context,
    ArmorSource source,
    List<LegendaryEntry> items,
  ) {
    if (items.isEmpty) return const [];
    final theme = Theme.of(context);
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Text(
            '${_sourceName(AppLocalizations.of(context)!, source)} '
            '(${items.where((e) => e.unlocked).length}/${items.length})',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
      _grid(items),
    ];
  }

  Widget _grid(List<LegendaryEntry> items) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    sliver: SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 68,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => LegendaryTile(entry: items[index]),
    ),
  );

  String _sourceName(AppLocalizations strings, ArmorSource source) =>
      switch (source) {
        ArmorSource.raids => strings.raids,
        ArmorSource.wvw => strings.legendarySourceWvw,
        ArmorSource.pvp => strings.legendarySourcePvp,
        ArmorSource.openWorld => strings.legendarySourceOpenWorld,
        ArmorSource.fractals => strings.legendarySourceFractals,
        ArmorSource.other => strings.legendaryOther,
      };

  String _groupName(AppLocalizations strings, LegendaryGroup group) =>
      switch (group) {
        LegendaryGroup.weapons => strings.legendaryWeapons,
        LegendaryGroup.heavyArmor => strings.legendaryHeavyArmor,
        LegendaryGroup.mediumArmor => strings.legendaryMediumArmor,
        LegendaryGroup.lightArmor => strings.legendaryLightArmor,
        LegendaryGroup.backItems => strings.legendaryBackItems,
        LegendaryGroup.trinkets => strings.legendaryTrinkets,
        LegendaryGroup.upgrades => strings.legendaryUpgrades,
        LegendaryGroup.other => strings.legendaryOther,
      };
}

class LegendaryTile extends StatelessWidget {
  // Luminance weights, so missing items keep their shape without color.
  static const _grayscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  final LegendaryEntry entry;

  const LegendaryTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final name = entry.item?.name ?? strings.unknownItem(entry.id);
    final status = entry.unlocked
        ? strings.legendaryUnlocked
        : strings.legendaryMissing;

    Widget box = ItemBox(item: entry.item, hero: 'armory ${entry.id}');
    if (!entry.unlocked) {
      box = Opacity(
        opacity: 0.45,
        child: ColorFiltered(colorFilter: _grayscale, child: box),
      );
    }

    return Center(
      child: Tooltip(
        message: name,
        excludeFromSemantics: true,
        child: Semantics(
          label: '$name, $status',
          button: entry.item != null,
          child: Stack(
            children: [
              box,
              if (entry.maxCount > 1)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        '${entry.count}/${entry.maxCount}',
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
