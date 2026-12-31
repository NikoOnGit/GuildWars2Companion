import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/core/widgets/simple_button.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/item/repositories/item.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class CachingConfigurationPage extends StatefulWidget {
  @override
  _CachingConfigurationPageState createState() =>
      _CachingConfigurationPageState();
}

class _CachingConfigurationPageState extends State<CachingConfigurationPage> {
  bool allowClearCache = true;

  late final AchievementRepository _achievementRepository;
  late final ItemRepository _itemRepository;
  late final BuildRepository _buildRepository;

  late Future<int> _cachedAchievementsFuture;
  late Future<int> _cachedItemsFuture;
  late Future<int> _cachedSkinsFuture;
  late Future<int> _cachedMinisFuture;
  late Future<int> _cachedSkillsFuture;
  late Future<int> _cachedTraitsFuture;

  @override
  void initState() {
    super.initState();

    _achievementRepository = RepositoryProvider.of<AchievementRepository>(
      context,
    );
    _itemRepository = RepositoryProvider.of<ItemRepository>(context);
    _buildRepository = RepositoryProvider.of<BuildRepository>(context);

    _cachedAchievementsFuture = _achievementRepository
        .getCachedAchievementsCount();
    _cachedItemsFuture = _itemRepository.getCachedItemsCount();
    _cachedSkinsFuture = _itemRepository.getCachedSkinsCount();
    _cachedMinisFuture = _itemRepository.getCachedMinisCount();
    _cachedSkillsFuture = _buildRepository.getCachedSkillsCount();
    _cachedTraitsFuture = _buildRepository.getCachedTraitsCount();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: Colors.blue,
      child: Scaffold(
        appBar: CompanionAppBar(title: strings.caching, color: Colors.blue),
        body: ListView(
          padding: clearBottomInset(context, const EdgeInsets.all(8.0)),
          children: <Widget>[
            _CachedDisplay(
              future: _cachedAchievementsFuture,
              header: strings.cachedAchievements,
            ),
            _CachedDisplay(
              future: _cachedItemsFuture,
              header: strings.cachedItems,
            ),
            _CachedDisplay(
              future: _cachedSkinsFuture,
              header: strings.cachedSkins,
            ),
            _CachedDisplay(
              future: _cachedMinisFuture,
              header: strings.cachedMinis,
            ),
            _CachedDisplay(
              future: _cachedSkillsFuture,
              header: strings.cachedSkills,
            ),
            _CachedDisplay(
              future: _cachedTraitsFuture,
              header: strings.cachedTraits,
            ),
            CompanionSimpleButton(
              text: allowClearCache
                  ? strings.clearCache
                  : strings.clearingCache,
              onPressed: allowClearCache
                  ? () => _clearCacheDialog(
                      context: context,
                      achievementRepository: _achievementRepository,
                      itemRepository: _itemRepository,
                      buildRepository: _buildRepository,
                    )
                  : null,
            ),
            Text(
              strings.cacheExplanation,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.left,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _clearCacheDialog({
    required BuildContext context,
    required AchievementRepository achievementRepository,
    required ItemRepository itemRepository,
    required BuildRepository buildRepository,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final strings = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(strings.clearCache),
          content: Text(strings.confirmClearCache),
          actions: <Widget>[
            TextButton(
              child: Text(strings.cancel, style: TextStyle(fontSize: 18.0)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text(strings.clearCache, style: TextStyle(fontSize: 18.0)),
              onPressed: () async {
                Navigator.of(context).pop();

                setState(() {
                  allowClearCache = false;
                });

                await achievementRepository.clearCache();
                await itemRepository.clearCache();
                await buildRepository.clearCache();

                setState(() {
                  allowClearCache = true;

                  _cachedAchievementsFuture = _achievementRepository
                      .getCachedAchievementsCount();
                  _cachedItemsFuture = _itemRepository.getCachedItemsCount();
                  _cachedSkinsFuture = _itemRepository.getCachedSkinsCount();
                  _cachedMinisFuture = _itemRepository.getCachedMinisCount();
                  _cachedSkillsFuture = _buildRepository.getCachedSkillsCount();
                  _cachedTraitsFuture = _buildRepository.getCachedTraitsCount();
                });
              },
            ),
          ],
        );
      },
    );
  }
}

class _CachedDisplay extends StatelessWidget {
  final Future<int> future;
  final String header;

  _CachedDisplay({required this.future, required this.header});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return FutureBuilder<int>(
      future: future,
      builder: (context, snapshot) {
        final count = snapshot.data;
        final value = snapshot.hasError
            ? strings.error
            : count != null
            ? GuildWarsUtil.intToString(count)
            : strings.loading;
        return Container(
          width: 400,
          margin: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  header,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(value, textAlign: TextAlign.end)),
            ],
          ),
        );
      },
    );
  }
}
