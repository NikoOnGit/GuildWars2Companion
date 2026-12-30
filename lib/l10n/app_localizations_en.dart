// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get characters => 'Characters';

  @override
  String get bank => 'Bank';

  @override
  String get trading => 'Trading';

  @override
  String get progression => 'Progression';

  @override
  String get theme => 'Theme';

  @override
  String get scheduledNotifications => 'Scheduled notifications';

  @override
  String get languageSettings => 'App, API and wiki language';

  @override
  String get appTranslationIncomplete => 'App translations are in progress. Some text remains in English.';

  @override
  String get timeNotation => 'Time notation';

  @override
  String get caching => 'Caching';

  @override
  String get faq => 'Frequently asked questions';

  @override
  String get changelog => 'Changelog';

  @override
  String get viewProject => 'View the project on GitHub';

  @override
  String get enjoyingApp => 'Enjoying the app?';

  @override
  String get reviewApp => 'Review the app';

  @override
  String reviewOnStore(String store) {
    return 'Review the app on the $store!';
  }

  @override
  String get eventTimerThanks => 'Thanks to the Guild Wars 2 Wiki and GW2.Ninja for the event timers.';

  @override
  String versionBuild(String version, String build) {
    return 'Version $version - Build $build';
  }

  @override
  String get changeLanguage => 'Change language';

  @override
  String get changeLanguageConfirmation => 'Change the app, API and wiki language? This clears cached data and requires an app restart for API data.';

  @override
  String get cancel => 'Cancel';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get systemTheme => 'Use system theme';

  @override
  String get hours24 => '24 hours';

  @override
  String get hours12 => '12 hours';

  @override
  String get wizardsVault => 'Wizard\'s Vault';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get special => 'Special';

  @override
  String get vaultPermission => 'Wizard\'s Vault requires an API key with account and progression permissions.';

  @override
  String get apiKeyInvalid => 'The API key is invalid or has expired.';

  @override
  String get apiPermissionsMissing => 'The API key does not have the required permissions.';

  @override
  String get vaultLoadFailed => 'Could not load Wizard\'s Vault objectives. Please try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noObjectives => 'No objectives are currently available.';

  @override
  String get refresh => 'Refresh';

  @override
  String get overallProgress => 'Overall progress';

  @override
  String astralItem(int amount, int item) {
    return '$amount Astral Acclaim - Item $item';
  }

  @override
  String astralTrack(String track, int amount) {
    return '$track - $amount Astral Acclaim';
  }

  @override
  String get claimed => 'Claimed';

  @override
  String get readyToClaim => 'Ready to claim';

  @override
  String get inProgress => 'In progress';

  @override
  String get welcome => 'Welcome ';

  @override
  String get playtime => 'Playtime';

  @override
  String get masteryLevel => 'Mastery level';

  @override
  String get achievements => 'Achievements';

  @override
  String get wallet => 'Wallet';

  @override
  String get worldBosses => 'World bosses';

  @override
  String get metaEvents => 'Meta Events';

  @override
  String get raids => 'Raids';

  @override
  String get dungeons => 'Dungeons';

  @override
  String get birthdayUnavailable => 'Birthday unavailable';

  @override
  String get nextBirthday => 'Next birthday';

  @override
  String birthdayNumber(String number) {
    return '$number birthday';
  }

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }
}
