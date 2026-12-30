// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get home => 'Accueil';

  @override
  String get characters => 'Personnages';

  @override
  String get bank => 'Banque';

  @override
  String get trading => 'Commerce';

  @override
  String get progression => 'Progression';

  @override
  String get theme => 'Thème';

  @override
  String get scheduledNotifications => 'Notifications programmées';

  @override
  String get languageSettings => 'Langue de l’application, de l’API et du wiki';

  @override
  String get appTranslationIncomplete => 'La traduction de l’application est en cours. Certains textes restent en anglais.';

  @override
  String get timeNotation => 'Format de l’heure';

  @override
  String get caching => 'Cache';

  @override
  String get faq => 'Questions fréquentes';

  @override
  String get changelog => 'Journal des modifications';

  @override
  String get viewProject => 'Voir le projet sur GitHub';

  @override
  String get enjoyingApp => 'Vous aimez l’application ?';

  @override
  String get reviewApp => 'Évaluer l’application';

  @override
  String reviewOnStore(String store) {
    return 'Évaluez l’application sur le $store !';
  }

  @override
  String get eventTimerThanks => 'Merci au wiki de Guild Wars 2 et à GW2.Ninja pour les horaires des événements.';

  @override
  String versionBuild(String version, String build) {
    return 'Version $version - Compilation $build';
  }

  @override
  String get changeLanguage => 'Changer de langue';

  @override
  String get changeLanguageConfirmation => 'Changer la langue de l’application, de l’API et du wiki ? Les données en cache seront effacées et l’application devra être redémarrée pour les données de l’API.';

  @override
  String get cancel => 'Annuler';

  @override
  String get lightTheme => 'Clair';

  @override
  String get darkTheme => 'Sombre';

  @override
  String get systemTheme => 'Utiliser le thème du système';

  @override
  String get hours24 => '24 heures';

  @override
  String get hours12 => '12 heures';

  @override
  String get wizardsVault => 'Chambre forte du sorcier';

  @override
  String get daily => 'Quotidien';

  @override
  String get weekly => 'Hebdomadaire';

  @override
  String get special => 'Spécial';

  @override
  String get vaultPermission => 'La Chambre forte du sorcier nécessite une clé API avec les autorisations de compte et de progression.';

  @override
  String get apiKeyInvalid => 'La clé API est invalide ou a expiré.';

  @override
  String get apiPermissionsMissing => 'La clé API ne dispose pas des autorisations nécessaires.';

  @override
  String get vaultLoadFailed => 'Impossible de charger les objectifs de la Chambre forte du sorcier. Veuillez réessayer.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get noObjectives => 'Aucun objectif n’est disponible pour le moment.';

  @override
  String get refresh => 'Actualiser';

  @override
  String get overallProgress => 'Progression globale';

  @override
  String astralItem(int amount, int item) {
    return '$amount acclamations astrales - Objet $item';
  }

  @override
  String astralTrack(String track, int amount) {
    return '$track - $amount acclamations astrales';
  }

  @override
  String get claimed => 'Récupéré';

  @override
  String get readyToClaim => 'Prêt à récupérer';

  @override
  String get inProgress => 'En cours';

  @override
  String get welcome => 'Bienvenue ';

  @override
  String get playtime => 'Temps de jeu';

  @override
  String get masteryLevel => 'Niveau de maîtrise';

  @override
  String get achievements => 'Succès';

  @override
  String get wallet => 'Portefeuille';

  @override
  String get worldBosses => 'Boss mondiaux';

  @override
  String get metaEvents => 'Méta-événements';

  @override
  String get raids => 'Raids';

  @override
  String get dungeons => 'Donjons';

  @override
  String get birthdayUnavailable => 'Anniversaire indisponible';

  @override
  String get nextBirthday => 'Prochain anniversaire';

  @override
  String birthdayNumber(String number) {
    return 'Anniversaire n° $number';
  }

  @override
  String get today => 'Aujourd’hui';

  @override
  String get tomorrow => 'Demain';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dans $days jours',
      one: 'Dans 1 jour',
    );
    return '$_temp0';
  }
}
