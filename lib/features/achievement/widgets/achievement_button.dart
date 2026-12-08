import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/coin.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/pages/achievement.dart';

class AchievementButton extends StatelessWidget {
  final bool includeProgression;
  final Achievement achievement;
  final String? categoryIcon;
  final String? levels;
  final String? hero;

  AchievementButton({
    required this.achievement,
    this.includeProgression = true,
    this.categoryIcon,
    this.levels,
    this.hero,
  });

  @override
  Widget build(BuildContext context) {
    return CompanionButton(
      title: achievement.name,
      height: 64.0,
      color: Colors.blueGrey,
      onTap: () {
        if (!achievement.loaded && !achievement.loading) {
          BlocProvider.of<AchievementBloc>(
            context,
          ).add(LoadAchievementDetailsEvent(achievementId: achievement.id));
        }

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AchievementPage(
              achievement: achievement,
              categoryIcon: categoryIcon,
              hero: hero,
              includeProgression: includeProgression,
            ),
          ),
        );
      },
      leading: _Leading(
        achievement: achievement,
        categoryIcon: categoryIcon,
        includeProgression: includeProgression,
        hero: hero,
      ),
      trailing: _Trailing(achievement: achievement),
      subtitles: levels == null ? [] : [levels!],
    );
  }
}

class _Trailing extends StatelessWidget {
  final Achievement achievement;

  _Trailing({required this.achievement});

  @override
  Widget build(BuildContext context) {
    int points = 0;
    achievement.tiers.forEach((t) => points += t.points);

    points = achievement.maxPoints;

    int coin = 0;
    bool item = false;
    String? region;
    bool title = false;

    achievement.rewards.forEach((reward) {
      switch (reward.type) {
        case 'Coins':
          coin = reward.count ?? 0;
          return;
        case 'Item':
          item = true;
          return;
        case 'Mastery':
          region = reward.region;
          return;
        case 'Title':
          title = true;
          return;
      }
    });

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        if (points > 0)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                points.toString(),
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Colors.white),
              ),
              Container(width: 4.0),
              Image.asset(Assets.progressionAp, height: 16.0),
            ],
          ),
        if (item || title || region != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (region != null)
                Image.asset(
                  Assets.getMasteryAsset(region!),
                  height: 16.0,
                  width: 16.0,
                ),
              if (item)
                Padding(
                  padding: EdgeInsets.only(left: 4.0),
                  child: Image.asset(
                    Assets.progressionChest,
                    height: 16.0,
                    width: 16.0,
                  ),
                ),
              if (title)
                Padding(
                  padding: region != null || item
                      ? EdgeInsets.only(left: 4.0)
                      : EdgeInsets.zero,
                  child: Image.asset(
                    Assets.progressionTitle,
                    width: 16.0,
                    height: 16.0,
                  ),
                ),
            ],
          ),
        if (coin > 0)
          CompanionCoin(coin, color: Colors.white, includeZero: false),
      ],
    );
  }
}

class _Leading extends StatelessWidget {
  final Achievement achievement;
  final bool includeProgression;
  final String? categoryIcon;
  final String? hero;

  _Leading({
    required this.achievement,
    required this.includeProgression,
    required this.categoryIcon,
    this.hero,
  });

  @override
  Widget build(BuildContext context) {
    final achievementProgress = achievement.progress;
    if (!includeProgression || achievementProgress == null) {
      return _Icon(
        achievement: achievement,
        categoryIcon: categoryIcon,
        hero: hero,
      );
    }

    int points = 0;
    achievement.tiers.forEach((t) => points += t.points);

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Column(
          mainAxisAlignment: !achievementProgress.done
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            if (achievementProgress.unlocked == false)
              FaIcon(FontAwesomeIcons.lock, color: Colors.black87, size: 28.0)
            else
              _Icon(
                achievement: achievement,
                categoryIcon: categoryIcon,
                hero: hero,
                height: 40.0,
              ),
            Builder(
              builder: (context) {
                double progress = achievement.maxPoints == 0
                    ? 0
                    : achievementProgress.points / achievement.maxPoints;

                return Column(
                  children: <Widget>[
                    Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(color: Colors.white),
                    ),
                    LinearProgressIndicator(
                      value: progress,
                      color: Colors.white,
                      backgroundColor: Colors.transparent,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        if (achievementProgress.done ||
            (achievement.maxPoints > 0 &&
                achievementProgress.points >= achievement.maxPoints))
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.white60,
            alignment: Alignment.center,
            child: FaIcon(
              FontAwesomeIcons.check,
              color: Colors.black87,
              size: 28.0,
            ),
          ),
      ],
    );
  }
}

class _Icon extends StatelessWidget {
  final Achievement achievement;
  final String? categoryIcon;
  final String? hero;
  final double height;

  _Icon({
    required this.achievement,
    required this.categoryIcon,
    this.height = 48.0,
    this.hero,
  });

  @override
  Widget build(BuildContext context) {
    final categoryIcon = this.categoryIcon;
    final Widget icon;
    if (achievement.icon == null &&
        categoryIcon != null &&
        categoryIcon.contains('assets')) {
      icon = Image.asset(categoryIcon, height: height);
    } else {
      icon = CompanionCachedImage(
        height: height,
        imageUrl: achievement.icon ?? categoryIcon,
        color: Colors.white,
        iconSize: 28,
        fit: BoxFit.fill,
      );
    }
    return hero == null ? icon : Hero(tag: hero!, child: icon);
  }
}
