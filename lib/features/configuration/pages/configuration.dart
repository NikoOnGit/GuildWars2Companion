import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/header.dart';
import 'package:guildwars2_companion/features/changelog/pages/changelog.dart';
import 'package:guildwars2_companion/features/configuration/pages/theme.dart';
import 'package:guildwars2_companion/features/configuration/pages/time.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

import 'caching.dart';
import 'faq.dart';
import 'language.dart';
import 'notifications.dart';

class ConfigurationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: Column(
        children: <Widget>[
          CompanionHeader(
            color: Theme.of(context).scaffoldBackgroundColor,
            enforceColor: true,
            foregroundColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
            includeBack: true,
            includeShadow: false,
            child: Column(
              children: <Widget>[
                Image.asset(Assets.appLogo, width: 80.0),
                Container(height: 4.0),
                Text(
                  'Guild Wars 2 Companion',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Theme.of(context).textTheme.displayMedium?.color,
                  ),
                ),
                Text(
                  'By Daniël Scholte / Revolt.2860',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                _AppVersion(),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 4.0,
                  ),
                  child: Text(
                    strings.eventTimerThanks,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 4.0,
                  ),
                  child: Text(
                    '©2010–2018 ArenaNet, LLC. All rights reserved. Guild Wars, Guild Wars 2, Heart of Thorns, Guild Wars 2: Path of Fire, ArenaNet, NCSOFT, the Interlocking NC Logo, and all associated logos and designs are trademarks or registered trademarks of NCSOFT Corporation. All other trademarks are the property of their respective owners.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                Container(height: 4.0),
                CompanionButton(
                  title: strings.theme,
                  color: Colors.blue,
                  leading: FaIcon(
                    FontAwesomeIcons.palette,
                    color: Colors.white,
                  ),
                  height: 64.0,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ThemeConfigurationPage(),
                    ),
                  ),
                ),
                CompanionButton(
                  title: strings.scheduledNotifications,
                  color: Colors.blue,
                  leading: FaIcon(
                    FontAwesomeIcons.solidBell,
                    color: Colors.white,
                  ),
                  height: 64.0,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => NotificationsPage(),
                    ),
                  ),
                ),
                CompanionButton(
                  title: strings.languageSettings,
                  color: Colors.blue,
                  leading: FaIcon(
                    FontAwesomeIcons.globeEurope,
                    color: Colors.white,
                  ),
                  height: 64.0,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => LanguageConfigurationPage(),
                    ),
                  ),
                ),
                CompanionButton(
                  title: strings.timeNotation,
                  color: Colors.blue,
                  leading: FaIcon(FontAwesomeIcons.clock, color: Colors.white),
                  height: 64.0,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => TimeConfigurationPage(),
                    ),
                  ),
                ),
                CompanionButton(
                  title: strings.caching,
                  color: Colors.blue,
                  leading: FaIcon(
                    FontAwesomeIcons.hourglassHalf,
                    color: Colors.white,
                  ),
                  height: 64.0,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => CachingConfigurationPage(),
                    ),
                  ),
                ),
                CompanionButton(
                  title: strings.faq,
                  color: Colors.blue,
                  leading: FaIcon(
                    FontAwesomeIcons.question,
                    color: Colors.white,
                  ),
                  height: 64.0,
                  onTap: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (context) => FaqPage())),
                ),
                CompanionButton(
                  title: strings.changelog,
                  color: Colors.blue,
                  leading: FaIcon(FontAwesomeIcons.listOl, color: Colors.white),
                  height: 64.0,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => ChangelogPage()),
                  ),
                ),
                CompanionButton(
                  title: strings.viewProject,
                  color: Colors.blue,
                  leading: FaIcon(FontAwesomeIcons.github, color: Colors.white),
                  height: 64.0,
                  onTap: () => Urls.launchUrl(Urls.repositoryUrl),
                ),
                Container(height: 8.0),
                Text(
                  strings.enjoyingApp,
                  style: Theme.of(context).textTheme.displayMedium,
                  textAlign: TextAlign.center,
                ),
                Text(
                  strings.reviewOnStore(_getPlatformName()),
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                SafeArea(
                  top: false,
                  left: false,
                  right: false,
                  child: InkWell(
                    onTap: () => Urls.launchUrl(_getPlatformUrl()),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          FaIcon(_getPlatformIcon()),
                          Container(width: 8.0),
                          Text(
                            strings.reviewApp,
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getPlatformUrl() {
    return Platform.isIOS
        ? 'https://apps.apple.com/us/app/gw2-companion/id1498072028'
        : 'https://play.google.com/store/apps/details?id=com.danielscholte.guildwars2_companion';
  }

  String _getPlatformName() {
    return Platform.isIOS ? 'App Store' : 'Play Store';
  }

  FaIconData _getPlatformIcon() {
    return Platform.isIOS
        ? FontAwesomeIcons.appStoreIos
        : FontAwesomeIcons.googlePlay;
  }
}

class _AppVersion extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Container();
        }

        if (!snapshot.hasData) {
          return Container(
            width: 32.0,
            height: 32.0,
            child: CircularProgressIndicator(),
          );
        }

        return Text(
          AppLocalizations.of(
            context,
          )!.versionBuild(snapshot.data!.version, snapshot.data!.buildNumber),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
        );
      },
    );
  }
}
