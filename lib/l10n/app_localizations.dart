import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('zh')
  ];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @characters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get characters;

  /// No description provided for @bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bank;

  /// No description provided for @trading.
  ///
  /// In en, this message translates to:
  /// **'Trading'**
  String get trading;

  /// No description provided for @progression.
  ///
  /// In en, this message translates to:
  /// **'Progression'**
  String get progression;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @scheduledNotifications.
  ///
  /// In en, this message translates to:
  /// **'Scheduled notifications'**
  String get scheduledNotifications;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'App, API and wiki language'**
  String get languageSettings;

  /// No description provided for @appTranslationIncomplete.
  ///
  /// In en, this message translates to:
  /// **'App translations are in progress. Some text remains in English.'**
  String get appTranslationIncomplete;

  /// No description provided for @timeNotation.
  ///
  /// In en, this message translates to:
  /// **'Time notation'**
  String get timeNotation;

  /// No description provided for @caching.
  ///
  /// In en, this message translates to:
  /// **'Caching'**
  String get caching;

  /// No description provided for @faq.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get faq;

  /// No description provided for @changelog.
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get changelog;

  /// No description provided for @viewProject.
  ///
  /// In en, this message translates to:
  /// **'View the project on GitHub'**
  String get viewProject;

  /// No description provided for @enjoyingApp.
  ///
  /// In en, this message translates to:
  /// **'Enjoying the app?'**
  String get enjoyingApp;

  /// No description provided for @reviewApp.
  ///
  /// In en, this message translates to:
  /// **'Review the app'**
  String get reviewApp;

  /// No description provided for @reviewOnStore.
  ///
  /// In en, this message translates to:
  /// **'Review the app on the {store}!'**
  String reviewOnStore(String store);

  /// No description provided for @eventTimerThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks to the Guild Wars 2 Wiki and GW2.Ninja for the event timers.'**
  String get eventTimerThanks;

  /// No description provided for @versionBuild.
  ///
  /// In en, this message translates to:
  /// **'Version {version} - Build {build}'**
  String versionBuild(String version, String build);

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @changeLanguageConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Change the app, API and wiki language? This clears cached data and requires an app restart for API data.'**
  String get changeLanguageConfirmation;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'Use system theme'**
  String get systemTheme;

  /// No description provided for @hours24.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get hours24;

  /// No description provided for @hours12.
  ///
  /// In en, this message translates to:
  /// **'12 hours'**
  String get hours12;

  /// No description provided for @wizardsVault.
  ///
  /// In en, this message translates to:
  /// **'Wizard\'s Vault'**
  String get wizardsVault;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @special.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get special;

  /// No description provided for @vaultPermission.
  ///
  /// In en, this message translates to:
  /// **'Wizard\'s Vault requires an API key with account and progression permissions.'**
  String get vaultPermission;

  /// No description provided for @apiKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'The API key is invalid or has expired.'**
  String get apiKeyInvalid;

  /// No description provided for @apiPermissionsMissing.
  ///
  /// In en, this message translates to:
  /// **'The API key does not have the required permissions.'**
  String get apiPermissionsMissing;

  /// No description provided for @vaultLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load Wizard\'s Vault objectives. Please try again.'**
  String get vaultLoadFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @noObjectives.
  ///
  /// In en, this message translates to:
  /// **'No objectives are currently available.'**
  String get noObjectives;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @overallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall progress'**
  String get overallProgress;

  /// No description provided for @astralItem.
  ///
  /// In en, this message translates to:
  /// **'{amount} Astral Acclaim - Item {item}'**
  String astralItem(int amount, int item);

  /// No description provided for @astralTrack.
  ///
  /// In en, this message translates to:
  /// **'{track} - {amount} Astral Acclaim'**
  String astralTrack(String track, int amount);

  /// No description provided for @claimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get claimed;

  /// No description provided for @readyToClaim.
  ///
  /// In en, this message translates to:
  /// **'Ready to claim'**
  String get readyToClaim;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome '**
  String get welcome;

  /// No description provided for @playtime.
  ///
  /// In en, this message translates to:
  /// **'Playtime'**
  String get playtime;

  /// No description provided for @masteryLevel.
  ///
  /// In en, this message translates to:
  /// **'Mastery level'**
  String get masteryLevel;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @worldBosses.
  ///
  /// In en, this message translates to:
  /// **'World bosses'**
  String get worldBosses;

  /// No description provided for @metaEvents.
  ///
  /// In en, this message translates to:
  /// **'Meta Events'**
  String get metaEvents;

  /// No description provided for @raids.
  ///
  /// In en, this message translates to:
  /// **'Raids'**
  String get raids;

  /// No description provided for @dungeons.
  ///
  /// In en, this message translates to:
  /// **'Dungeons'**
  String get dungeons;

  /// No description provided for @birthdayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Birthday unavailable'**
  String get birthdayUnavailable;

  /// No description provided for @nextBirthday.
  ///
  /// In en, this message translates to:
  /// **'Next birthday'**
  String get nextBirthday;

  /// No description provided for @birthdayNumber.
  ///
  /// In en, this message translates to:
  /// **'{number} birthday'**
  String birthdayNumber(String number);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{In 1 day} other{In {days} days}}'**
  String inDays(int days);

  /// No description provided for @characterSummary.
  ///
  /// In en, this message translates to:
  /// **'Level {level} {race} {profession}'**
  String characterSummary(int level, String race, String profession);

  /// No description provided for @characterPlaytime.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, one{1 hour of playtime} other{{hours} hours of playtime}}'**
  String characterPlaytime(int hours);

  /// No description provided for @characterMetadataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some character title or profession details are unavailable.'**
  String get characterMetadataUnavailable;

  /// No description provided for @retryCharacterDetails.
  ///
  /// In en, this message translates to:
  /// **'Retry character details'**
  String get retryCharacterDetails;

  /// No description provided for @characterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Character unavailable'**
  String get characterUnavailable;

  /// No description provided for @characterTitleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Title {id} unavailable'**
  String characterTitleUnavailable(String id);

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @deaths.
  ///
  /// In en, this message translates to:
  /// **'Deaths'**
  String get deaths;

  /// No description provided for @craftingDisciplines.
  ///
  /// In en, this message translates to:
  /// **'Crafting disciplines'**
  String get craftingDisciplines;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @builds.
  ///
  /// In en, this message translates to:
  /// **'Builds'**
  String get builds;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @unnamedEquipmentBuild.
  ///
  /// In en, this message translates to:
  /// **'Nameless equipment build'**
  String get unnamedEquipmentBuild;

  /// No description provided for @unnamedBuild.
  ///
  /// In en, this message translates to:
  /// **'Nameless build'**
  String get unnamedBuild;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @buildUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Build unavailable'**
  String get buildUnavailable;

  /// No description provided for @numberedBuildUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Build {number} unavailable'**
  String numberedBuildUnavailable(int number);

  /// No description provided for @someDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some details unavailable'**
  String get someDetailsUnavailable;

  /// No description provided for @someItemDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some item details are unavailable.'**
  String get someItemDetailsUnavailable;

  /// No description provided for @bagUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Bag unavailable'**
  String get bagUnavailable;

  /// No description provided for @itemDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Item {id}, details unavailable'**
  String itemDetailsUnavailable(int id);

  /// No description provided for @errorLoadingCharacter.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the character'**
  String get errorLoadingCharacter;

  /// No description provided for @errorLoadingCharacters.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the characters'**
  String get errorLoadingCharacters;

  /// No description provided for @errorLoadingCharacterDetails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the character details'**
  String get errorLoadingCharacterDetails;

  /// No description provided for @errorLoadingEquipmentTab.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the equipment tab'**
  String get errorLoadingEquipmentTab;

  /// No description provided for @errorLoadingBuild.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the build'**
  String get errorLoadingBuild;

  /// No description provided for @checkInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection'**
  String get checkInternetConnection;

  /// No description provided for @clickToRetry.
  ///
  /// In en, this message translates to:
  /// **'Click here to try again'**
  String get clickToRetry;

  /// No description provided for @materials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get materials;

  /// No description provided for @sharedInventory.
  ///
  /// In en, this message translates to:
  /// **'Shared inventory'**
  String get sharedInventory;

  /// No description provided for @buildStorage.
  ///
  /// In en, this message translates to:
  /// **'Build storage'**
  String get buildStorage;

  /// No description provided for @bankSlots.
  ///
  /// In en, this message translates to:
  /// **'{used} / {total} slots'**
  String bankSlots(int used, int total);

  /// No description provided for @bankMetadataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some bank item or category details are unavailable.'**
  String get bankMetadataUnavailable;

  /// No description provided for @retryBank.
  ///
  /// In en, this message translates to:
  /// **'Retry loading bank'**
  String get retryBank;

  /// No description provided for @buildDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some build details are unavailable.'**
  String get buildDetailsUnavailable;

  /// No description provided for @retryBuildDetails.
  ///
  /// In en, this message translates to:
  /// **'Retry build details'**
  String get retryBuildDetails;

  /// No description provided for @detailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Details unavailable'**
  String get detailsUnavailable;

  /// No description provided for @errorLoadingBank.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the bank'**
  String get errorLoadingBank;

  /// No description provided for @errorLoadingSharedInventory.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the shared inventory'**
  String get errorLoadingSharedInventory;

  /// No description provided for @errorLoadingMaterials.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the material storage'**
  String get errorLoadingMaterials;

  /// No description provided for @errorLoadingBuildStorage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the build storage'**
  String get errorLoadingBuildStorage;

  /// No description provided for @faqProgressQuestion.
  ///
  /// In en, this message translates to:
  /// **'Why are my achievement points or mastery level incorrect?'**
  String get faqProgressQuestion;

  /// No description provided for @faqProgressAnswer.
  ///
  /// In en, this message translates to:
  /// **'All data in the GW2 Companion app is retrieved from the official Guild Wars 2 API.\nSome achievements and masteries are currently missing from the API, causing the total points to differ from the in-game number.\nOnce ArenaNet updates the API to include the missing achievements and masteries, these should automatically appear in the app.'**
  String get faqProgressAnswer;

  /// No description provided for @noScheduledNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications scheduled'**
  String get noScheduledNotifications;

  /// No description provided for @noEventNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications scheduled for this event'**
  String get noEventNotifications;

  /// No description provided for @notificationBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, one{1 minute before {when}} other{{minutes} minutes before {when}}}'**
  String notificationBefore(int minutes, String when);

  /// No description provided for @notificationAt.
  ///
  /// In en, this message translates to:
  /// **'When spawning at {when}'**
  String notificationAt(String when);

  /// No description provided for @removeScheduledNotification.
  ///
  /// In en, this message translates to:
  /// **'Remove scheduled notification'**
  String get removeScheduledNotification;

  /// No description provided for @removeScheduledNotificationConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure that you want to remove this scheduled notification?'**
  String get removeScheduledNotificationConfirmation;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @cachedAchievements.
  ///
  /// In en, this message translates to:
  /// **'Cached achievements'**
  String get cachedAchievements;

  /// No description provided for @cachedItems.
  ///
  /// In en, this message translates to:
  /// **'Cached items'**
  String get cachedItems;

  /// No description provided for @cachedSkins.
  ///
  /// In en, this message translates to:
  /// **'Cached skins'**
  String get cachedSkins;

  /// No description provided for @cachedMinis.
  ///
  /// In en, this message translates to:
  /// **'Cached minis'**
  String get cachedMinis;

  /// No description provided for @cachedSkills.
  ///
  /// In en, this message translates to:
  /// **'Cached skills'**
  String get cachedSkills;

  /// No description provided for @cachedTraits.
  ///
  /// In en, this message translates to:
  /// **'Cached traits'**
  String get cachedTraits;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @clearingCache.
  ///
  /// In en, this message translates to:
  /// **'Clearing cache...'**
  String get clearingCache;

  /// No description provided for @confirmClearCache.
  ///
  /// In en, this message translates to:
  /// **'Are you sure that you want to clear the cache?'**
  String get confirmClearCache;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @cacheExplanation.
  ///
  /// In en, this message translates to:
  /// **'Caching allows GW2 Companion to load quicker while saving bandwidth and reducing the possibility for connection failures.\nOnly mostly static data such as achievements and items are cached. Progression isn\'t cached.\nExperiencing issues with cached data, such as outdated information? Try clearing the cache.'**
  String get cacheExplanation;

  /// No description provided for @tradingPost.
  ///
  /// In en, this message translates to:
  /// **'Trading Post'**
  String get tradingPost;

  /// No description provided for @buying.
  ///
  /// In en, this message translates to:
  /// **'Buying'**
  String get buying;

  /// No description provided for @selling.
  ///
  /// In en, this message translates to:
  /// **'Selling'**
  String get selling;

  /// No description provided for @bought.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get bought;

  /// No description provided for @sold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get sold;

  /// No description provided for @deliveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Delivery unavailable.'**
  String get deliveryUnavailable;

  /// No description provided for @transactionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Transactions unavailable.'**
  String get transactionsUnavailable;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFound;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @itemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Item {id} (details unavailable)'**
  String itemUnavailable(int id);

  /// No description provided for @errorLoadingTradingPost.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the trading post'**
  String get errorLoadingTradingPost;

  /// No description provided for @deliveryItems.
  ///
  /// In en, this message translates to:
  /// **'Items: '**
  String get deliveryItems;

  /// No description provided for @deliveryFunds.
  ///
  /// In en, this message translates to:
  /// **'Funds: '**
  String get deliveryFunds;

  /// No description provided for @deliveryItemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Item {id}\nQuantity: {count}\nDetails unavailable'**
  String deliveryItemUnavailable(int id, int count);

  /// No description provided for @buyers.
  ///
  /// In en, this message translates to:
  /// **'Buyers'**
  String get buyers;

  /// No description provided for @sellers.
  ///
  /// In en, this message translates to:
  /// **'Sellers'**
  String get sellers;

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders found'**
  String get noOrdersFound;

  /// No description provided for @quantityOrdered.
  ///
  /// In en, this message translates to:
  /// **'{quantity} Ordered'**
  String quantityOrdered(String quantity);

  /// No description provided for @quantityAvailable.
  ///
  /// In en, this message translates to:
  /// **'{quantity} Available'**
  String quantityAvailable(String quantity);

  /// No description provided for @errorLoadingListings.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the listings'**
  String get errorLoadingListings;

  /// No description provided for @storedKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'Stored API key is missing'**
  String get storedKeyMissing;

  /// No description provided for @accountApiError.
  ///
  /// In en, this message translates to:
  /// **'Api error: {message}'**
  String accountApiError(String message);

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error'**
  String get networkError;

  /// No description provided for @apiKeyAdded.
  ///
  /// In en, this message translates to:
  /// **'Api Key added'**
  String get apiKeyAdded;

  /// No description provided for @apiKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Api Key removed'**
  String get apiKeyRemoved;

  /// No description provided for @errorLoadingSavedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading saved accounts'**
  String get errorLoadingSavedAccounts;

  /// No description provided for @masteries.
  ///
  /// In en, this message translates to:
  /// **'Masteries'**
  String get masteries;

  /// No description provided for @favoriteAchievements.
  ///
  /// In en, this message translates to:
  /// **'Favorite achievements'**
  String get favoriteAchievements;

  /// No description provided for @masteriesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Masteries are unavailable.'**
  String get masteriesUnavailable;

  /// No description provided for @achievementsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Achievements are unavailable.'**
  String get achievementsUnavailable;

  /// No description provided for @errorLoadingProgression.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading progression'**
  String get errorLoadingProgression;

  /// No description provided for @masteryProgressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mastery progress is unavailable.'**
  String get masteryProgressUnavailable;

  /// No description provided for @retryMasteries.
  ///
  /// In en, this message translates to:
  /// **'Retry loading masteries'**
  String get retryMasteries;

  /// No description provided for @masteryNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This mastery is no longer available.'**
  String get masteryNoLongerAvailable;

  /// No description provided for @masteryLevelNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This mastery level is no longer available.'**
  String get masteryLevelNoLongerAvailable;

  /// No description provided for @errorLoadingMasteries.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the masteries'**
  String get errorLoadingMasteries;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @masteryPoints.
  ///
  /// In en, this message translates to:
  /// **'Mastery points'**
  String get masteryPoints;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experience;

  /// No description provided for @enterKeyQr.
  ///
  /// In en, this message translates to:
  /// **'Enter Api Key by Qr Code'**
  String get enterKeyQr;

  /// No description provided for @enterKeyText.
  ///
  /// In en, this message translates to:
  /// **'Enter Api Key by text'**
  String get enterKeyText;

  /// No description provided for @getApiKey.
  ///
  /// In en, this message translates to:
  /// **'How do I get an Api Key?'**
  String get getApiKey;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @addApiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your Guild Wars 2 Api Key'**
  String get addApiKeyTitle;

  /// No description provided for @apiKey.
  ///
  /// In en, this message translates to:
  /// **'Api Key'**
  String get apiKey;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @noApiKeys.
  ///
  /// In en, this message translates to:
  /// **'No Api Keys found'**
  String get noApiKeys;

  /// No description provided for @addKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Add one using the button in the bottom right corner.'**
  String get addKeyHint;

  /// No description provided for @scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan your Qr Code'**
  String get scanQrCode;

  /// No description provided for @cameraWaiting.
  ///
  /// In en, this message translates to:
  /// **'Taking too long? The app might not have permission to use the camera.'**
  String get cameraWaiting;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable. Check camera permission and try again.'**
  String get cameraUnavailable;

  /// No description provided for @checkingApiKey.
  ///
  /// In en, this message translates to:
  /// **'Checking Api Key...'**
  String get checkingApiKey;

  /// No description provided for @dateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Date unavailable'**
  String get dateUnavailable;

  /// No description provided for @dateAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {date}'**
  String dateAdded(String date);

  /// No description provided for @keyInstructionsIntro.
  ///
  /// In en, this message translates to:
  /// **'To use the Guild Wars 2 Companion app, you need to generate a personal Api Key on the Arenanet website:'**
  String get keyInstructionsIntro;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @keyInstructionsCreate.
  ///
  /// In en, this message translates to:
  /// **'After navigating to the above mentioned website, click on the \'New Key\' button to generate a new key.'**
  String get keyInstructionsCreate;

  /// No description provided for @keyInstructionsPermissions.
  ///
  /// In en, this message translates to:
  /// **'On the next page, enter a name for the key and select which elements you want to app to have access to.'**
  String get keyInstructionsPermissions;

  /// No description provided for @keyInstructionsRecommendation.
  ///
  /// In en, this message translates to:
  /// **'We recommend to select all the options to get the optimal experience.'**
  String get keyInstructionsRecommendation;

  /// No description provided for @keyInstructionsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Keep in mind, the app can only retrieve the selected information. The app cannot make any changes to your account, and the retrieved information will stay on your phone and won\'t be shared.'**
  String get keyInstructionsPrivacy;

  /// No description provided for @keyInstructionsFinish.
  ///
  /// In en, this message translates to:
  /// **'After creating a new api key, copy and paste the key in the app, or scan the qr code.'**
  String get keyInstructionsFinish;

  /// No description provided for @searchItems.
  ///
  /// In en, this message translates to:
  /// **'Search items'**
  String get searchItems;

  /// No description provided for @itemSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Item name or ID'**
  String get itemSearchHint;

  /// No description provided for @itemSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter an item name or ID to search your bank, materials and characters.'**
  String get itemSearchPrompt;

  /// No description provided for @itemSearchNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching items found.'**
  String get itemSearchNoMatches;

  /// No description provided for @itemSearchNoMatchesIncomplete.
  ///
  /// In en, this message translates to:
  /// **'No matches in the items searched so far. The search is incomplete.'**
  String get itemSearchNoMatchesIncomplete;

  /// No description provided for @itemSearchLoading.
  ///
  /// In en, this message translates to:
  /// **'Still loading: {locations}'**
  String itemSearchLoading(String locations);

  /// No description provided for @itemSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not be loaded: {locations}'**
  String itemSearchUnavailable(String locations);

  /// No description provided for @itemSearchNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Not searched (missing API key permission): {locations}'**
  String itemSearchNoPermission(String locations);

  /// No description provided for @itemSearchMissingDetails.
  ///
  /// In en, this message translates to:
  /// **'Some item details are unavailable. Search by ID to find those items.'**
  String get itemSearchMissingDetails;

  /// No description provided for @itemSearchQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {count}'**
  String itemSearchQuantity(int count);

  /// No description provided for @unknownItem.
  ///
  /// In en, this message translates to:
  /// **'Item {id}'**
  String unknownItem(int id);

  /// No description provided for @characterInventory.
  ///
  /// In en, this message translates to:
  /// **'{name}: inventory'**
  String characterInventory(String name);

  /// No description provided for @characterEquipment.
  ///
  /// In en, this message translates to:
  /// **'{name}: equipment'**
  String characterEquipment(String name);

  /// No description provided for @farmTracking.
  ///
  /// In en, this message translates to:
  /// **'Farm tracking'**
  String get farmTracking;

  /// No description provided for @farmIntro.
  ///
  /// In en, this message translates to:
  /// **'Shows the net change in items and currencies between two snapshots of your bank, materials, characters and wallet. Buying, spending and moving items elsewhere also count. Trading Post earnings count once you collect them. The game API can lag behind the game by a few minutes. The session is saved on this device until you start a new one.'**
  String get farmIntro;

  /// No description provided for @farmStart.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get farmStart;

  /// No description provided for @farmCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare now'**
  String get farmCompare;

  /// No description provided for @farmNewSession.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get farmNewSession;

  /// No description provided for @farmDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard the current farming session?'**
  String get farmDiscardConfirm;

  /// No description provided for @farmStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Started: {time}'**
  String farmStartedAt(String time);

  /// No description provided for @farmComparedAt.
  ///
  /// In en, this message translates to:
  /// **'Compared: {time}'**
  String farmComparedAt(String time);

  /// No description provided for @farmNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes found.'**
  String get farmNoChanges;

  /// No description provided for @farmNotCompared.
  ///
  /// In en, this message translates to:
  /// **'Not compared: {locations}'**
  String farmNotCompared(String locations);

  /// No description provided for @farmReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your items and currencies could not be read. Please try again.'**
  String get farmReadFailed;

  /// No description provided for @farmNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Farm tracking needs the inventories permission on your API key.'**
  String get farmNoPermission;

  /// No description provided for @farmCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get farmCurrencies;

  /// No description provided for @farmItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get farmItems;

  /// No description provided for @farmUnknownCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency {id}'**
  String farmUnknownCurrency(int id);

  /// No description provided for @legendaryArmory.
  ///
  /// In en, this message translates to:
  /// **'Legendary armory'**
  String get legendaryArmory;

  /// No description provided for @legendaryArmoryUnlocked.
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String legendaryArmoryUnlocked(int unlocked, int total);

  /// No description provided for @legendaryArmoryHint.
  ///
  /// In en, this message translates to:
  /// **'Only legendaries added to the armory count as unlocked.'**
  String get legendaryArmoryHint;

  /// No description provided for @legendaryArmoryNoPermission.
  ///
  /// In en, this message translates to:
  /// **'The legendary armory needs the inventories and unlocks permissions on your API key.'**
  String get legendaryArmoryNoPermission;

  /// No description provided for @errorLoadingLegendaryArmory.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the legendary armory'**
  String get errorLoadingLegendaryArmory;

  /// No description provided for @legendaryArmoryMissingDetails.
  ///
  /// In en, this message translates to:
  /// **'Some item details are unavailable.'**
  String get legendaryArmoryMissingDetails;

  /// No description provided for @legendaryUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get legendaryUnlocked;

  /// No description provided for @legendaryMissing.
  ///
  /// In en, this message translates to:
  /// **'Not unlocked'**
  String get legendaryMissing;

  /// No description provided for @legendaryWeapons.
  ///
  /// In en, this message translates to:
  /// **'Weapons'**
  String get legendaryWeapons;

  /// No description provided for @legendaryHeavyArmor.
  ///
  /// In en, this message translates to:
  /// **'Heavy armor'**
  String get legendaryHeavyArmor;

  /// No description provided for @legendaryMediumArmor.
  ///
  /// In en, this message translates to:
  /// **'Medium armor'**
  String get legendaryMediumArmor;

  /// No description provided for @legendaryLightArmor.
  ///
  /// In en, this message translates to:
  /// **'Light armor'**
  String get legendaryLightArmor;

  /// No description provided for @legendaryBackItems.
  ///
  /// In en, this message translates to:
  /// **'Back items'**
  String get legendaryBackItems;

  /// No description provided for @legendaryTrinkets.
  ///
  /// In en, this message translates to:
  /// **'Trinkets'**
  String get legendaryTrinkets;

  /// No description provided for @legendaryUpgrades.
  ///
  /// In en, this message translates to:
  /// **'Runes, sigils and relics'**
  String get legendaryUpgrades;

  /// No description provided for @legendaryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get legendaryOther;

  /// No description provided for @legendarySourceWvw.
  ///
  /// In en, this message translates to:
  /// **'WvW'**
  String get legendarySourceWvw;

  /// No description provided for @legendarySourcePvp.
  ///
  /// In en, this message translates to:
  /// **'PvP'**
  String get legendarySourcePvp;

  /// No description provided for @legendarySourceOpenWorld.
  ///
  /// In en, this message translates to:
  /// **'Open world'**
  String get legendarySourceOpenWorld;

  /// No description provided for @legendarySourceFractals.
  ///
  /// In en, this message translates to:
  /// **'Fractals'**
  String get legendarySourceFractals;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'es', 'fr', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
