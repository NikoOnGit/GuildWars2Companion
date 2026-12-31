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

  @override
  String characterSummary(int level, String race, String profession) {
    return 'Level $level $race $profession';
  }

  @override
  String characterPlaytime(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours of playtime',
      one: '1 hour of playtime',
    );
    return '$_temp0';
  }

  @override
  String get characterMetadataUnavailable => 'Some character title or profession details are unavailable.';

  @override
  String get retryCharacterDetails => 'Retry character details';

  @override
  String get characterUnavailable => 'Character unavailable';

  @override
  String characterTitleUnavailable(String id) {
    return 'Title $id unavailable';
  }

  @override
  String get level => 'Level';

  @override
  String get deaths => 'Deaths';

  @override
  String get craftingDisciplines => 'Crafting disciplines';

  @override
  String get equipment => 'Equipment';

  @override
  String get builds => 'Builds';

  @override
  String get inventory => 'Inventory';

  @override
  String get unnamedEquipmentBuild => 'Nameless equipment build';

  @override
  String get unnamedBuild => 'Nameless build';

  @override
  String get active => 'Active';

  @override
  String get buildUnavailable => 'Build unavailable';

  @override
  String numberedBuildUnavailable(int number) {
    return 'Build $number unavailable';
  }

  @override
  String get someDetailsUnavailable => 'Some details unavailable';

  @override
  String get someItemDetailsUnavailable => 'Some item details are unavailable.';

  @override
  String get bagUnavailable => 'Bag unavailable';

  @override
  String itemDetailsUnavailable(int id) {
    return 'Item $id, details unavailable';
  }

  @override
  String get errorLoadingCharacter => 'Something went wrong while loading the character';

  @override
  String get errorLoadingCharacters => 'Something went wrong while loading the characters';

  @override
  String get errorLoadingCharacterDetails => 'Something went wrong while loading the character details';

  @override
  String get errorLoadingEquipmentTab => 'Something went wrong while loading the equipment tab';

  @override
  String get errorLoadingBuild => 'Something went wrong while loading the build';

  @override
  String get checkInternetConnection => 'Please check your internet connection';

  @override
  String get clickToRetry => 'Click here to try again';

  @override
  String get materials => 'Materials';

  @override
  String get sharedInventory => 'Shared inventory';

  @override
  String get buildStorage => 'Build storage';

  @override
  String bankSlots(int used, int total) {
    return '$used / $total slots';
  }

  @override
  String get bankMetadataUnavailable => 'Some bank item or category details are unavailable.';

  @override
  String get retryBank => 'Retry loading bank';

  @override
  String get buildDetailsUnavailable => 'Some build details are unavailable.';

  @override
  String get retryBuildDetails => 'Retry build details';

  @override
  String get detailsUnavailable => 'Details unavailable';

  @override
  String get errorLoadingBank => 'Something went wrong while loading the bank';

  @override
  String get errorLoadingSharedInventory => 'Something went wrong while loading the shared inventory';

  @override
  String get errorLoadingMaterials => 'Something went wrong while loading the material storage';

  @override
  String get errorLoadingBuildStorage => 'Something went wrong while loading the build storage';

  @override
  String get faqProgressQuestion => 'Why are my achievement points or mastery level incorrect?';

  @override
  String get faqProgressAnswer => 'All data in the GW2 Companion app is retrieved from the official Guild Wars 2 API.\nSome achievements and masteries are currently missing from the API, causing the total points to differ from the in-game number.\nOnce ArenaNet updates the API to include the missing achievements and masteries, these should automatically appear in the app.';

  @override
  String get noScheduledNotifications => 'No notifications scheduled';

  @override
  String get noEventNotifications => 'No notifications scheduled for this event';

  @override
  String notificationBefore(int minutes, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes before $when',
      one: '1 minute before $when',
    );
    return '$_temp0';
  }

  @override
  String notificationAt(String when) {
    return 'When spawning at $when';
  }

  @override
  String get removeScheduledNotification => 'Remove scheduled notification';

  @override
  String get removeScheduledNotificationConfirmation => 'Are you sure that you want to remove this scheduled notification?';

  @override
  String get remove => 'Remove';

  @override
  String get cachedAchievements => 'Cached achievements';

  @override
  String get cachedItems => 'Cached items';

  @override
  String get cachedSkins => 'Cached skins';

  @override
  String get cachedMinis => 'Cached minis';

  @override
  String get cachedSkills => 'Cached skills';

  @override
  String get cachedTraits => 'Cached traits';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get clearingCache => 'Clearing cache...';

  @override
  String get confirmClearCache => 'Are you sure that you want to clear the cache?';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get cacheExplanation => 'Caching allows GW2 Companion to load quicker while saving bandwidth and reducing the possibility for connection failures.\nOnly mostly static data such as achievements and items are cached. Progression isn\'t cached.\nExperiencing issues with cached data, such as outdated information? Try clearing the cache.';

  @override
  String get tradingPost => 'Trading Post';

  @override
  String get buying => 'Buying';

  @override
  String get selling => 'Selling';

  @override
  String get bought => 'Bought';

  @override
  String get sold => 'Sold';

  @override
  String get deliveryUnavailable => 'Delivery unavailable.';

  @override
  String get transactionsUnavailable => 'Transactions unavailable.';

  @override
  String get noItemsFound => 'No items found';

  @override
  String get retry => 'Retry';

  @override
  String itemUnavailable(int id) {
    return 'Item $id (details unavailable)';
  }

  @override
  String get errorLoadingTradingPost => 'Something went wrong while loading the trading post';

  @override
  String get deliveryItems => 'Items: ';

  @override
  String get deliveryFunds => 'Funds: ';

  @override
  String deliveryItemUnavailable(int id, int count) {
    return 'Item $id\nQuantity: $count\nDetails unavailable';
  }

  @override
  String get buyers => 'Buyers';

  @override
  String get sellers => 'Sellers';

  @override
  String get noOrdersFound => 'No orders found';

  @override
  String quantityOrdered(String quantity) {
    return '$quantity Ordered';
  }

  @override
  String quantityAvailable(String quantity) {
    return '$quantity Available';
  }

  @override
  String get errorLoadingListings => 'Something went wrong while loading the listings';

  @override
  String get storedKeyMissing => 'Stored API key is missing';

  @override
  String accountApiError(String message) {
    return 'Api error: $message';
  }

  @override
  String get networkError => 'Network error';

  @override
  String get apiKeyAdded => 'Api Key added';

  @override
  String get apiKeyRemoved => 'Api Key removed';

  @override
  String get errorLoadingSavedAccounts => 'Something went wrong while loading saved accounts';

  @override
  String get masteries => 'Masteries';

  @override
  String get favoriteAchievements => 'Favorite achievements';

  @override
  String get masteriesUnavailable => 'Masteries are unavailable.';

  @override
  String get achievementsUnavailable => 'Achievements are unavailable.';

  @override
  String get errorLoadingProgression => 'Something went wrong while loading progression';

  @override
  String get masteryProgressUnavailable => 'Mastery progress is unavailable.';

  @override
  String get retryMasteries => 'Retry loading masteries';

  @override
  String get masteryNoLongerAvailable => 'This mastery is no longer available.';

  @override
  String get masteryLevelNoLongerAvailable => 'This mastery level is no longer available.';

  @override
  String get errorLoadingMasteries => 'Something went wrong while loading the masteries';

  @override
  String get completed => 'Completed';

  @override
  String get description => 'Description';

  @override
  String get region => 'Region';

  @override
  String get masteryPoints => 'Mastery points';

  @override
  String get experience => 'Experience';

  @override
  String get enterKeyQr => 'Enter Api Key by Qr Code';

  @override
  String get enterKeyText => 'Enter Api Key by text';

  @override
  String get getApiKey => 'How do I get an Api Key?';

  @override
  String get settings => 'Settings';

  @override
  String get addApiKeyTitle => 'Add your Guild Wars 2 Api Key';

  @override
  String get apiKey => 'Api Key';

  @override
  String get add => 'Add';

  @override
  String get noApiKeys => 'No Api Keys found';

  @override
  String get addKeyHint => 'Add one using the button in the bottom right corner.';

  @override
  String get scanQrCode => 'Scan your Qr Code';

  @override
  String get cameraWaiting => 'Taking too long? The app might not have permission to use the camera.';

  @override
  String get cameraUnavailable => 'Camera unavailable. Check camera permission and try again.';

  @override
  String get checkingApiKey => 'Checking Api Key...';

  @override
  String get dateUnavailable => 'Date unavailable';

  @override
  String dateAdded(String date) {
    return 'Added: $date';
  }

  @override
  String get keyInstructionsIntro => 'To use the Guild Wars 2 Companion app, you need to generate a personal Api Key on the Arenanet website:';

  @override
  String get instructions => 'Instructions';

  @override
  String get keyInstructionsCreate => 'After navigating to the above mentioned website, click on the \'New Key\' button to generate a new key.';

  @override
  String get keyInstructionsPermissions => 'On the next page, enter a name for the key and select which elements you want to app to have access to.';

  @override
  String get keyInstructionsRecommendation => 'We recommend to select all the options to get the optimal experience.';

  @override
  String get keyInstructionsPrivacy => 'Keep in mind, the app can only retrieve the selected information. The app cannot make any changes to your account, and the retrieved information will stay on your phone and won\'t be shared.';

  @override
  String get keyInstructionsFinish => 'After creating a new api key, copy and paste the key in the app, or scan the qr code.';

  @override
  String get searchItems => 'Search items';

  @override
  String get itemSearchHint => 'Item name or ID';

  @override
  String get itemSearchPrompt => 'Enter an item name or ID to search your bank, materials and characters.';

  @override
  String get itemSearchNoMatches => 'No matching items found.';

  @override
  String get itemSearchNoMatchesIncomplete => 'No matches in the items searched so far. The search is incomplete.';

  @override
  String itemSearchLoading(String locations) {
    return 'Still loading: $locations';
  }

  @override
  String itemSearchUnavailable(String locations) {
    return 'Could not be loaded: $locations';
  }

  @override
  String itemSearchNoPermission(String locations) {
    return 'Not searched (missing API key permission): $locations';
  }

  @override
  String get itemSearchMissingDetails => 'Some item details are unavailable. Search by ID to find those items.';

  @override
  String itemSearchQuantity(int count) {
    return 'Quantity: $count';
  }

  @override
  String unknownItem(int id) {
    return 'Item $id';
  }

  @override
  String characterInventory(String name) {
    return '$name: inventory';
  }

  @override
  String characterEquipment(String name) {
    return '$name: equipment';
  }

  @override
  String get farmTracking => 'Farm tracking';

  @override
  String get farmIntro => 'Shows the net change in items and currencies between two snapshots of your bank, materials, characters and wallet. Buying, spending and moving items elsewhere also count. Trading Post earnings count once you collect them. The game API can lag behind the game by a few minutes. The session is saved on this device until you start a new one.';

  @override
  String get farmStart => 'Start session';

  @override
  String get farmCompare => 'Compare now';

  @override
  String get farmNewSession => 'New session';

  @override
  String get farmDiscardConfirm => 'Discard the current farming session?';

  @override
  String farmStartedAt(String time) {
    return 'Started: $time';
  }

  @override
  String farmComparedAt(String time) {
    return 'Compared: $time';
  }

  @override
  String get farmNoChanges => 'No changes found.';

  @override
  String farmNotCompared(String locations) {
    return 'Not compared: $locations';
  }

  @override
  String get farmReadFailed => 'Your items and currencies could not be read. Please try again.';

  @override
  String get farmNoPermission => 'Farm tracking needs the inventories permission on your API key.';

  @override
  String get farmCurrencies => 'Currencies';

  @override
  String get farmItems => 'Items';

  @override
  String farmUnknownCurrency(int id) {
    return 'Currency $id';
  }

  @override
  String get legendaryArmory => 'Legendary armory';

  @override
  String legendaryArmoryUnlocked(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String get legendaryArmoryHint => 'Only legendaries added to the armory count as unlocked.';

  @override
  String get legendaryArmoryNoPermission => 'The legendary armory needs the inventories and unlocks permissions on your API key.';

  @override
  String get errorLoadingLegendaryArmory => 'Something went wrong while loading the legendary armory';

  @override
  String get legendaryArmoryMissingDetails => 'Some item details are unavailable.';

  @override
  String get legendaryUnlocked => 'Unlocked';

  @override
  String get legendaryMissing => 'Not unlocked';

  @override
  String get legendaryWeapons => 'Weapons';

  @override
  String get legendaryHeavyArmor => 'Heavy armor';

  @override
  String get legendaryMediumArmor => 'Medium armor';

  @override
  String get legendaryLightArmor => 'Light armor';

  @override
  String get legendaryBackItems => 'Back items';

  @override
  String get legendaryTrinkets => 'Trinkets';

  @override
  String get legendaryUpgrades => 'Runes, sigils and relics';

  @override
  String get legendaryOther => 'Other';

  @override
  String get legendarySourceWvw => 'WvW';

  @override
  String get legendarySourcePvp => 'PvP';

  @override
  String get legendarySourceOpenWorld => 'Open world';

  @override
  String get legendarySourceFractals => 'Fractals';
}
