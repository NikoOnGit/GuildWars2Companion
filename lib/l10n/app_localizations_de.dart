// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get home => 'Start';

  @override
  String get characters => 'Charaktere';

  @override
  String get bank => 'Bank';

  @override
  String get trading => 'Handel';

  @override
  String get progression => 'Fortschritt';

  @override
  String get theme => 'Design';

  @override
  String get scheduledNotifications => 'Geplante Benachrichtigungen';

  @override
  String get languageSettings => 'App-, API- und Wiki-Sprache';

  @override
  String get appTranslationIncomplete => 'Die App-Übersetzung ist noch nicht abgeschlossen. Einige Texte sind weiterhin auf Englisch.';

  @override
  String get timeNotation => 'Zeitformat';

  @override
  String get caching => 'Zwischenspeicher';

  @override
  String get faq => 'Häufig gestellte Fragen';

  @override
  String get changelog => 'Änderungsprotokoll';

  @override
  String get viewProject => 'Projekt auf GitHub ansehen';

  @override
  String get enjoyingApp => 'Gefällt dir die App?';

  @override
  String get reviewApp => 'App bewerten';

  @override
  String reviewOnStore(String store) {
    return 'Bewerte die App im $store!';
  }

  @override
  String get eventTimerThanks => 'Vielen Dank an das Guild Wars 2 Wiki und GW2.Ninja für die Event-Timer.';

  @override
  String versionBuild(String version, String build) {
    return 'Version $version - Build $build';
  }

  @override
  String get changeLanguage => 'Sprache ändern';

  @override
  String get changeLanguageConfirmation => 'Sprache für App, API und Wiki ändern? Zwischengespeicherte Daten werden gelöscht. Für API-Daten ist ein Neustart der App erforderlich.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get lightTheme => 'Hell';

  @override
  String get darkTheme => 'Dunkel';

  @override
  String get systemTheme => 'Systemdesign verwenden';

  @override
  String get hours24 => '24 Stunden';

  @override
  String get hours12 => '12 Stunden';

  @override
  String get wizardsVault => 'Gewölbe des Zauberers';

  @override
  String get daily => 'Täglich';

  @override
  String get weekly => 'Wöchentlich';

  @override
  String get special => 'Spezial';

  @override
  String get vaultPermission => 'Das Gewölbe des Zauberers benötigt einen API-Schlüssel mit Konto- und Fortschrittsberechtigung.';

  @override
  String get apiKeyInvalid => 'Der API-Schlüssel ist ungültig oder abgelaufen.';

  @override
  String get apiPermissionsMissing => 'Dem API-Schlüssel fehlen die erforderlichen Berechtigungen.';

  @override
  String get vaultLoadFailed => 'Die Ziele des Gewölbes konnten nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get noObjectives => 'Derzeit sind keine Ziele verfügbar.';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get overallProgress => 'Gesamtfortschritt';

  @override
  String astralItem(int amount, int item) {
    return '$amount Astraler Ruhm - Gegenstand $item';
  }

  @override
  String astralTrack(String track, int amount) {
    return '$track - $amount Astraler Ruhm';
  }

  @override
  String get claimed => 'Abgeholt';

  @override
  String get readyToClaim => 'Bereit zum Abholen';

  @override
  String get inProgress => 'In Bearbeitung';

  @override
  String get welcome => 'Willkommen ';

  @override
  String get playtime => 'Spielzeit';

  @override
  String get masteryLevel => 'Beherrschung';

  @override
  String get achievements => 'Erfolge';

  @override
  String get wallet => 'Geldbörse';

  @override
  String get worldBosses => 'Weltbosse';

  @override
  String get metaEvents => 'Meta-Events';

  @override
  String get raids => 'Schlachtzüge';

  @override
  String get dungeons => 'Verliese';

  @override
  String get birthdayUnavailable => 'Geburtstag nicht verfügbar';

  @override
  String get nextBirthday => 'Nächster Geburtstag';

  @override
  String birthdayNumber(String number) {
    return '$number. Geburtstag';
  }

  @override
  String get today => 'Heute';

  @override
  String get tomorrow => 'Morgen';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days Tagen',
      one: 'In 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String characterSummary(int level, String race, String profession) {
    return 'Stufe $level $race $profession';
  }

  @override
  String characterPlaytime(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours Stunden Spielzeit',
      one: '1 Stunde Spielzeit',
    );
    return '$_temp0';
  }

  @override
  String get characterMetadataUnavailable => 'Einige Titel- oder Berufsdetails sind nicht verfügbar.';

  @override
  String get retryCharacterDetails => 'Charakterdetails erneut laden';

  @override
  String get characterUnavailable => 'Charakter nicht verfügbar';

  @override
  String characterTitleUnavailable(String id) {
    return 'Titel $id nicht verfügbar';
  }

  @override
  String get level => 'Stufe';

  @override
  String get deaths => 'Tode';

  @override
  String get craftingDisciplines => 'Handwerk';

  @override
  String get equipment => 'Ausrüstung';

  @override
  String get builds => 'Builds';

  @override
  String get inventory => 'Inventar';

  @override
  String get unnamedEquipmentBuild => 'Unbenannte Ausrüstungsvorlage';

  @override
  String get unnamedBuild => 'Unbenannter Build';

  @override
  String get active => 'Aktiv';

  @override
  String get buildUnavailable => 'Build nicht verfügbar';

  @override
  String numberedBuildUnavailable(int number) {
    return 'Build $number nicht verfügbar';
  }

  @override
  String get someDetailsUnavailable => 'Einige Details nicht verfügbar';

  @override
  String get someItemDetailsUnavailable => 'Einige Gegenstandsdetails sind nicht verfügbar.';

  @override
  String get bagUnavailable => 'Tasche nicht verfügbar';

  @override
  String itemDetailsUnavailable(int id) {
    return 'Gegenstand $id, Details nicht verfügbar';
  }

  @override
  String get errorLoadingCharacter => 'Beim Laden des Charakters ist ein Fehler aufgetreten';

  @override
  String get errorLoadingCharacters => 'Beim Laden der Charaktere ist ein Fehler aufgetreten';

  @override
  String get errorLoadingCharacterDetails => 'Beim Laden der Charakterdetails ist ein Fehler aufgetreten';

  @override
  String get errorLoadingEquipmentTab => 'Beim Laden der Ausrüstungsvorlage ist ein Fehler aufgetreten';

  @override
  String get errorLoadingBuild => 'Beim Laden des Builds ist ein Fehler aufgetreten';

  @override
  String get checkInternetConnection => 'Bitte überprüfe deine Internetverbindung';

  @override
  String get clickToRetry => 'Hier tippen, um es erneut zu versuchen';

  @override
  String get materials => 'Materialien';

  @override
  String get sharedInventory => 'Gemeinsames Inventar';

  @override
  String get buildStorage => 'Build-Speicher';

  @override
  String bankSlots(int used, int total) {
    return '$used / $total Plätze';
  }

  @override
  String get bankMetadataUnavailable => 'Einige Gegenstands- oder Kategoriedetails der Bank sind nicht verfügbar.';

  @override
  String get retryBank => 'Bank erneut laden';

  @override
  String get buildDetailsUnavailable => 'Einige Build-Details sind nicht verfügbar.';

  @override
  String get retryBuildDetails => 'Build-Details erneut laden';

  @override
  String get detailsUnavailable => 'Details nicht verfügbar';

  @override
  String get errorLoadingBank => 'Beim Laden der Bank ist ein Fehler aufgetreten';

  @override
  String get errorLoadingSharedInventory => 'Beim Laden des gemeinsamen Inventars ist ein Fehler aufgetreten';

  @override
  String get errorLoadingMaterials => 'Beim Laden des Materiallagers ist ein Fehler aufgetreten';

  @override
  String get errorLoadingBuildStorage => 'Beim Laden des Build-Speichers ist ein Fehler aufgetreten';

  @override
  String get faqProgressQuestion => 'Warum stimmen meine Erfolgspunkte oder meine Beherrschungsstufe nicht?';

  @override
  String get faqProgressAnswer => 'Alle Daten in GW2 Companion stammen aus der offiziellen Guild Wars 2 API.\nEinige Erfolge und Beherrschungen fehlen derzeit in der API, sodass die Gesamtwerte von den Werten im Spiel abweichen.\nSobald ArenaNet die fehlenden Erfolge und Beherrschungen zur API hinzufügt, sollten sie automatisch in der App erscheinen.';

  @override
  String get noScheduledNotifications => 'Keine Benachrichtigungen geplant';

  @override
  String get noEventNotifications => 'Keine Benachrichtigungen für dieses Ereignis geplant';

  @override
  String notificationBefore(int minutes, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten vor $when',
      one: '1 Minute vor $when',
    );
    return '$_temp0';
  }

  @override
  String notificationAt(String when) {
    return 'Beim Erscheinen: $when';
  }

  @override
  String get removeScheduledNotification => 'Geplante Benachrichtigung entfernen';

  @override
  String get removeScheduledNotificationConfirmation => 'Möchtest du diese geplante Benachrichtigung wirklich entfernen?';

  @override
  String get remove => 'Entfernen';

  @override
  String get cachedAchievements => 'Gespeicherte Erfolge';

  @override
  String get cachedItems => 'Gespeicherte Gegenstände';

  @override
  String get cachedSkins => 'Gespeicherte Skins';

  @override
  String get cachedMinis => 'Gespeicherte Minis';

  @override
  String get cachedSkills => 'Gespeicherte Fertigkeiten';

  @override
  String get cachedTraits => 'Gespeicherte Eigenschaften';

  @override
  String get clearCache => 'Cache leeren';

  @override
  String get clearingCache => 'Cache wird geleert...';

  @override
  String get confirmClearCache => 'Möchtest du den Cache wirklich leeren?';

  @override
  String get loading => 'Laden...';

  @override
  String get error => 'Fehler';

  @override
  String get cacheExplanation => 'Der Cache beschleunigt GW2 Companion, spart Datenvolumen und verringert mögliche Verbindungsfehler.\nGespeichert werden hauptsächlich unveränderliche Daten wie Erfolge und Gegenstände, nicht jedoch Fortschritte.\nBei Problemen mit gespeicherten Daten, etwa veralteten Informationen, kannst du den Cache leeren.';

  @override
  String get tradingPost => 'Handelsposten';

  @override
  String get buying => 'Kauf';

  @override
  String get selling => 'Verkauf';

  @override
  String get bought => 'Gekauft';

  @override
  String get sold => 'Verkauft';

  @override
  String get deliveryUnavailable => 'Abholung nicht verfügbar.';

  @override
  String get transactionsUnavailable => 'Transaktionen nicht verfügbar.';

  @override
  String get noItemsFound => 'Keine Gegenstände gefunden';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String itemUnavailable(int id) {
    return 'Gegenstand $id (Details nicht verfügbar)';
  }

  @override
  String get errorLoadingTradingPost => 'Beim Laden des Handelspostens ist ein Fehler aufgetreten';

  @override
  String get deliveryItems => 'Gegenstände: ';

  @override
  String get deliveryFunds => 'Guthaben: ';

  @override
  String deliveryItemUnavailable(int id, int count) {
    return 'Gegenstand $id\nAnzahl: $count\nDetails nicht verfügbar';
  }

  @override
  String get buyers => 'Käufer';

  @override
  String get sellers => 'Verkäufer';

  @override
  String get noOrdersFound => 'Keine Bestellungen gefunden';

  @override
  String quantityOrdered(String quantity) {
    return '$quantity bestellt';
  }

  @override
  String quantityAvailable(String quantity) {
    return '$quantity verfügbar';
  }

  @override
  String get errorLoadingListings => 'Beim Laden der Angebote ist ein Fehler aufgetreten';

  @override
  String get storedKeyMissing => 'Gespeicherter API-Schlüssel fehlt';

  @override
  String accountApiError(String message) {
    return 'API-Fehler: $message';
  }

  @override
  String get networkError => 'Netzwerkfehler';

  @override
  String get apiKeyAdded => 'API-Schlüssel hinzugefügt';

  @override
  String get apiKeyRemoved => 'API-Schlüssel entfernt';

  @override
  String get errorLoadingSavedAccounts => 'Beim Laden der gespeicherten Konten ist ein Fehler aufgetreten';

  @override
  String get masteries => 'Beherrschungen';

  @override
  String get favoriteAchievements => 'Favorisierte Erfolge';

  @override
  String get masteriesUnavailable => 'Beherrschungen sind nicht verfügbar.';

  @override
  String get achievementsUnavailable => 'Erfolge sind nicht verfügbar.';

  @override
  String get errorLoadingProgression => 'Beim Laden des Fortschritts ist ein Fehler aufgetreten';

  @override
  String get masteryProgressUnavailable => 'Beherrschungsfortschritt ist nicht verfügbar.';

  @override
  String get retryMasteries => 'Beherrschungen erneut laden';

  @override
  String get masteryNoLongerAvailable => 'Diese Beherrschung ist nicht mehr verfügbar.';

  @override
  String get masteryLevelNoLongerAvailable => 'Diese Beherrschungsstufe ist nicht mehr verfügbar.';

  @override
  String get errorLoadingMasteries => 'Beim Laden der Beherrschungen ist ein Fehler aufgetreten';

  @override
  String get completed => 'Abgeschlossen';

  @override
  String get description => 'Beschreibung';

  @override
  String get region => 'Region';

  @override
  String get masteryPoints => 'Beherrschungspunkte';

  @override
  String get experience => 'Erfahrung';

  @override
  String get enterKeyQr => 'API-Schlüssel per QR-Code eingeben';

  @override
  String get enterKeyText => 'API-Schlüssel als Text eingeben';

  @override
  String get getApiKey => 'Wie erhalte ich einen API-Schlüssel?';

  @override
  String get settings => 'Einstellungen';

  @override
  String get addApiKeyTitle => 'Guild Wars 2 API-Schlüssel hinzufügen';

  @override
  String get apiKey => 'API-Schlüssel';

  @override
  String get add => 'Hinzufügen';

  @override
  String get noApiKeys => 'Keine API-Schlüssel gefunden';

  @override
  String get addKeyHint => 'Füge über die Schaltfläche unten rechts einen hinzu.';

  @override
  String get scanQrCode => 'QR-Code scannen';

  @override
  String get cameraWaiting => 'Dauert es zu lange? Die App hat möglicherweise keine Kameraberechtigung.';

  @override
  String get cameraUnavailable => 'Kamera nicht verfügbar. Prüfe die Kameraberechtigung und versuche es erneut.';

  @override
  String get checkingApiKey => 'API-Schlüssel wird geprüft...';

  @override
  String get dateUnavailable => 'Datum nicht verfügbar';

  @override
  String dateAdded(String date) {
    return 'Hinzugefügt: $date';
  }

  @override
  String get keyInstructionsIntro => 'Für die Guild Wars 2 Companion App benötigst du einen persönlichen API-Schlüssel von der ArenaNet-Webseite:';

  @override
  String get instructions => 'Anleitung';

  @override
  String get keyInstructionsCreate => 'Öffne die oben genannte Webseite und wähle „Neuer Schlüssel“, um einen Schlüssel zu erstellen.';

  @override
  String get keyInstructionsPermissions => 'Gib auf der nächsten Seite einen Namen für den Schlüssel ein und wähle die Daten aus, auf die die App zugreifen darf.';

  @override
  String get keyInstructionsRecommendation => 'Für das beste Nutzungserlebnis empfehlen wir, alle Optionen auszuwählen.';

  @override
  String get keyInstructionsPrivacy => 'Die App kann nur die ausgewählten Informationen abrufen. Sie kann keine Änderungen an deinem Konto vornehmen. Die abgerufenen Informationen bleiben auf deinem Telefon und werden nicht weitergegeben.';

  @override
  String get keyInstructionsFinish => 'Kopiere den erstellten API-Schlüssel in die App oder scanne den QR-Code.';

  @override
  String get searchItems => 'Gegenstände suchen';

  @override
  String get itemSearchHint => 'Gegenstandsname oder ID';

  @override
  String get itemSearchPrompt => 'Gib einen Gegenstandsnamen oder eine ID ein, um Bank, Materialien und Charaktere zu durchsuchen.';

  @override
  String get itemSearchNoMatches => 'Keine passenden Gegenstände gefunden.';

  @override
  String get itemSearchNoMatchesIncomplete => 'Keine Treffer in den bisher durchsuchten Gegenständen. Die Suche ist unvollständig.';

  @override
  String itemSearchLoading(String locations) {
    return 'Wird noch geladen: $locations';
  }

  @override
  String itemSearchUnavailable(String locations) {
    return 'Konnte nicht geladen werden: $locations';
  }

  @override
  String itemSearchNoPermission(String locations) {
    return 'Nicht durchsucht (fehlende API-Schlüssel-Berechtigung): $locations';
  }

  @override
  String get itemSearchMissingDetails => 'Einige Gegenstandsdetails sind nicht verfügbar. Suche nach der ID, um diese Gegenstände zu finden.';

  @override
  String itemSearchQuantity(int count) {
    return 'Anzahl: $count';
  }

  @override
  String unknownItem(int id) {
    return 'Gegenstand $id';
  }

  @override
  String characterInventory(String name) {
    return '$name: Inventar';
  }

  @override
  String characterEquipment(String name) {
    return '$name: Ausrüstung';
  }

  @override
  String get farmTracking => 'Farm-Verfolgung';

  @override
  String get farmIntro => 'Zeigt die Nettoänderung deiner Gegenstände und Währungen zwischen zwei Momentaufnahmen von Bank, Materialien, Charakteren und Geldbörse. Käufe, Verbrauch und Verschieben an andere Orte zählen ebenfalls. Handelsposten-Erlöse zählen erst, wenn du sie abgeholt hast. Die Spiel-API kann dem Spiel einige Minuten hinterherhinken. Die Sitzung bleibt auf diesem Gerät gespeichert, bis du eine neue beginnst.';

  @override
  String get farmStart => 'Sitzung starten';

  @override
  String get farmCompare => 'Jetzt vergleichen';

  @override
  String get farmNewSession => 'Neue Sitzung';

  @override
  String get farmDiscardConfirm => 'Aktuelle Farm-Sitzung verwerfen?';

  @override
  String farmStartedAt(String time) {
    return 'Gestartet: $time';
  }

  @override
  String farmComparedAt(String time) {
    return 'Verglichen: $time';
  }

  @override
  String get farmNoChanges => 'Keine Änderungen gefunden.';

  @override
  String farmNotCompared(String locations) {
    return 'Nicht verglichen: $locations';
  }

  @override
  String get farmReadFailed => 'Deine Gegenstände und Währungen konnten nicht gelesen werden. Bitte versuche es erneut.';

  @override
  String get farmNoPermission => 'Für die Farm-Verfolgung benötigt dein API-Schlüssel die Berechtigung „inventories“.';

  @override
  String get farmCurrencies => 'Währungen';

  @override
  String get farmItems => 'Gegenstände';

  @override
  String farmUnknownCurrency(int id) {
    return 'Währung $id';
  }

  @override
  String get legendaryArmory => 'Legendäre Rüstkammer';

  @override
  String legendaryArmoryUnlocked(int unlocked, int total) {
    return '$unlocked von $total freigeschaltet';
  }

  @override
  String get legendaryArmoryHint => 'Nur Legendäre, die der Rüstkammer hinzugefügt wurden, gelten als freigeschaltet.';

  @override
  String get legendaryArmoryNoPermission => 'Die Legendäre Rüstkammer benötigt die Berechtigungen „inventories“ und „unlocks“ für deinen API-Schlüssel.';

  @override
  String get errorLoadingLegendaryArmory => 'Beim Laden der Legendären Rüstkammer ist ein Fehler aufgetreten';

  @override
  String get legendaryArmoryMissingDetails => 'Einige Gegenstandsdetails sind nicht verfügbar.';

  @override
  String get legendaryUnlocked => 'Freigeschaltet';

  @override
  String get legendaryMissing => 'Nicht freigeschaltet';

  @override
  String get legendaryWeapons => 'Waffen';

  @override
  String get legendaryHeavyArmor => 'Schwere Rüstung';

  @override
  String get legendaryMediumArmor => 'Mittlere Rüstung';

  @override
  String get legendaryLightArmor => 'Leichte Rüstung';

  @override
  String get legendaryBackItems => 'Rückengegenstände';

  @override
  String get legendaryTrinkets => 'Schmuckstücke';

  @override
  String get legendaryUpgrades => 'Runen, Sigille und Relikte';

  @override
  String get legendaryOther => 'Sonstiges';

  @override
  String get legendarySourceWvw => 'WvW';

  @override
  String get legendarySourcePvp => 'PvP';

  @override
  String get legendarySourceOpenWorld => 'Offene Welt';

  @override
  String get legendarySourceFractals => 'Fraktale';
}
