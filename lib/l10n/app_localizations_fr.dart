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

  @override
  String characterSummary(int level, String race, String profession) {
    return 'Niveau $level $race $profession';
  }

  @override
  String characterPlaytime(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours heures de jeu',
      one: '$hours heure de jeu',
    );
    return '$_temp0';
  }

  @override
  String get characterMetadataUnavailable => 'Certains détails du titre ou de la profession sont indisponibles.';

  @override
  String get retryCharacterDetails => 'Réessayer les détails du personnage';

  @override
  String get characterUnavailable => 'Personnage indisponible';

  @override
  String characterTitleUnavailable(String id) {
    return 'Titre $id indisponible';
  }

  @override
  String get level => 'Niveau';

  @override
  String get deaths => 'Morts';

  @override
  String get craftingDisciplines => 'Artisanat';

  @override
  String get equipment => 'Équipement';

  @override
  String get builds => 'Configurations';

  @override
  String get inventory => 'Inventaire';

  @override
  String get unnamedEquipmentBuild => 'Modèle d’équipement sans nom';

  @override
  String get unnamedBuild => 'Configuration sans nom';

  @override
  String get active => 'Active';

  @override
  String get buildUnavailable => 'Configuration indisponible';

  @override
  String numberedBuildUnavailable(int number) {
    return 'Configuration $number indisponible';
  }

  @override
  String get someDetailsUnavailable => 'Certains détails sont indisponibles';

  @override
  String get someItemDetailsUnavailable => 'Certains détails d’objets sont indisponibles.';

  @override
  String get bagUnavailable => 'Sac indisponible';

  @override
  String itemDetailsUnavailable(int id) {
    return 'Objet $id, détails indisponibles';
  }

  @override
  String get errorLoadingCharacter => 'Une erreur s’est produite lors du chargement du personnage';

  @override
  String get errorLoadingCharacters => 'Une erreur s’est produite lors du chargement des personnages';

  @override
  String get errorLoadingCharacterDetails => 'Une erreur s’est produite lors du chargement des détails du personnage';

  @override
  String get errorLoadingEquipmentTab => 'Une erreur s’est produite lors du chargement du modèle d’équipement';

  @override
  String get errorLoadingBuild => 'Une erreur s’est produite lors du chargement de la configuration';

  @override
  String get checkInternetConnection => 'Vérifiez votre connexion Internet';

  @override
  String get clickToRetry => 'Appuyez ici pour réessayer';

  @override
  String get materials => 'Matériaux';

  @override
  String get sharedInventory => 'Inventaire partagé';

  @override
  String get buildStorage => 'Stockage de configurations';

  @override
  String bankSlots(int used, int total) {
    return '$used / $total emplacements';
  }

  @override
  String get bankMetadataUnavailable => 'Certains détails d’objets ou de catégories de la banque sont indisponibles.';

  @override
  String get retryBank => 'Recharger la banque';

  @override
  String get buildDetailsUnavailable => 'Certains détails de configuration sont indisponibles.';

  @override
  String get retryBuildDetails => 'Réessayer les détails de configuration';

  @override
  String get detailsUnavailable => 'Détails indisponibles';

  @override
  String get errorLoadingBank => 'Une erreur s’est produite lors du chargement de la banque';

  @override
  String get errorLoadingSharedInventory => 'Une erreur s’est produite lors du chargement de l’inventaire partagé';

  @override
  String get errorLoadingMaterials => 'Une erreur s’est produite lors du chargement du stockage de matériaux';

  @override
  String get errorLoadingBuildStorage => 'Une erreur s’est produite lors du chargement du stockage de configurations';

  @override
  String get faqProgressQuestion => 'Pourquoi mes points de succès ou mon niveau de maîtrise sont-ils incorrects ?';

  @override
  String get faqProgressAnswer => 'Toutes les données de GW2 Companion proviennent de l’API officielle de Guild Wars 2.\nCertains succès et maîtrises manquent actuellement dans l’API ; les totaux peuvent donc différer de ceux du jeu.\nQuand ArenaNet ajoutera les succès et maîtrises manquants à l’API, ils devraient apparaître automatiquement dans l’application.';

  @override
  String get noScheduledNotifications => 'Aucune notification programmée';

  @override
  String get noEventNotifications => 'Aucune notification programmée pour cet événement';

  @override
  String notificationBefore(int minutes, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes avant $when',
      one: '$minutes minute avant $when',
    );
    return '$_temp0';
  }

  @override
  String notificationAt(String when) {
    return 'À l’apparition : $when';
  }

  @override
  String get removeScheduledNotification => 'Supprimer la notification programmée';

  @override
  String get removeScheduledNotificationConfirmation => 'Voulez-vous supprimer cette notification programmée ?';

  @override
  String get remove => 'Supprimer';

  @override
  String get cachedAchievements => 'Succès en cache';

  @override
  String get cachedItems => 'Objets en cache';

  @override
  String get cachedSkins => 'Apparences en cache';

  @override
  String get cachedMinis => 'Miniatures en cache';

  @override
  String get cachedSkills => 'Compétences en cache';

  @override
  String get cachedTraits => 'Aptitudes en cache';

  @override
  String get clearCache => 'Vider le cache';

  @override
  String get clearingCache => 'Vidage du cache...';

  @override
  String get confirmClearCache => 'Voulez-vous vraiment vider le cache ?';

  @override
  String get loading => 'Chargement...';

  @override
  String get error => 'Erreur';

  @override
  String get cacheExplanation => 'Le cache permet à GW2 Companion de charger plus vite, d’économiser des données et de réduire les risques d’erreur de connexion.\nSeules les données principalement statiques, comme les succès et les objets, sont mises en cache ; la progression ne l’est pas.\nEn cas de données obsolètes ou d’autres problèmes liés au cache, essayez de le vider.';

  @override
  String get tradingPost => 'Comptoir';

  @override
  String get buying => 'Achats';

  @override
  String get selling => 'Ventes';

  @override
  String get bought => 'Achetés';

  @override
  String get sold => 'Vendus';

  @override
  String get deliveryUnavailable => 'Livraison indisponible.';

  @override
  String get transactionsUnavailable => 'Transactions indisponibles.';

  @override
  String get noItemsFound => 'Aucun objet trouvé';

  @override
  String get retry => 'Réessayer';

  @override
  String itemUnavailable(int id) {
    return 'Objet $id (détails indisponibles)';
  }

  @override
  String get errorLoadingTradingPost => 'Une erreur s’est produite lors du chargement du comptoir';

  @override
  String get deliveryItems => 'Objets : ';

  @override
  String get deliveryFunds => 'Fonds : ';

  @override
  String deliveryItemUnavailable(int id, int count) {
    return 'Objet $id\nQuantité : $count\nDétails indisponibles';
  }

  @override
  String get buyers => 'Acheteurs';

  @override
  String get sellers => 'Vendeurs';

  @override
  String get noOrdersFound => 'Aucune commande trouvée';

  @override
  String quantityOrdered(String quantity) {
    return '$quantity commandés';
  }

  @override
  String quantityAvailable(String quantity) {
    return '$quantity disponibles';
  }

  @override
  String get errorLoadingListings => 'Une erreur s’est produite lors du chargement des offres';

  @override
  String get storedKeyMissing => 'La clé API enregistrée est introuvable';

  @override
  String accountApiError(String message) {
    return 'Erreur API : $message';
  }

  @override
  String get networkError => 'Erreur réseau';

  @override
  String get apiKeyAdded => 'Clé API ajoutée';

  @override
  String get apiKeyRemoved => 'Clé API supprimée';

  @override
  String get errorLoadingSavedAccounts => 'Une erreur s’est produite lors du chargement des comptes enregistrés';

  @override
  String get masteries => 'Maîtrises';

  @override
  String get favoriteAchievements => 'Succès favoris';

  @override
  String get masteriesUnavailable => 'Les maîtrises sont indisponibles.';

  @override
  String get achievementsUnavailable => 'Les succès sont indisponibles.';

  @override
  String get errorLoadingProgression => 'Une erreur s’est produite lors du chargement de la progression';

  @override
  String get masteryProgressUnavailable => 'La progression des maîtrises est indisponible.';

  @override
  String get retryMasteries => 'Recharger les maîtrises';

  @override
  String get masteryNoLongerAvailable => 'Cette maîtrise n’est plus disponible.';

  @override
  String get masteryLevelNoLongerAvailable => 'Ce niveau de maîtrise n’est plus disponible.';

  @override
  String get errorLoadingMasteries => 'Une erreur s’est produite lors du chargement des maîtrises';

  @override
  String get completed => 'Terminé';

  @override
  String get description => 'Description';

  @override
  String get region => 'Région';

  @override
  String get masteryPoints => 'Points de maîtrise';

  @override
  String get experience => 'Expérience';

  @override
  String get enterKeyQr => 'Saisir une clé API par code QR';

  @override
  String get enterKeyText => 'Saisir une clé API en texte';

  @override
  String get getApiKey => 'Comment obtenir une clé API ?';

  @override
  String get settings => 'Paramètres';

  @override
  String get addApiKeyTitle => 'Ajouter votre clé API Guild Wars 2';

  @override
  String get apiKey => 'Clé API';

  @override
  String get add => 'Ajouter';

  @override
  String get noApiKeys => 'Aucune clé API trouvée';

  @override
  String get addKeyHint => 'Ajoutez-en une à l’aide du bouton en bas à droite.';

  @override
  String get scanQrCode => 'Scanner votre code QR';

  @override
  String get cameraWaiting => 'Cela prend trop de temps ? L’application n’a peut-être pas l’autorisation d’utiliser la caméra.';

  @override
  String get cameraUnavailable => 'Caméra indisponible. Vérifiez l’autorisation d’accès à la caméra et réessayez.';

  @override
  String get checkingApiKey => 'Vérification de la clé API...';

  @override
  String get dateUnavailable => 'Date indisponible';

  @override
  String dateAdded(String date) {
    return 'Ajoutée : $date';
  }

  @override
  String get keyInstructionsIntro => 'Pour utiliser Guild Wars 2 Companion, vous devez créer une clé API personnelle sur le site d’ArenaNet :';

  @override
  String get instructions => 'Instructions';

  @override
  String get keyInstructionsCreate => 'Sur le site indiqué ci-dessus, cliquez sur « Nouvelle clé » pour créer une clé.';

  @override
  String get keyInstructionsPermissions => 'Sur la page suivante, saisissez un nom pour la clé et choisissez les informations auxquelles l’application peut accéder.';

  @override
  String get keyInstructionsRecommendation => 'Nous vous conseillons de sélectionner toutes les options pour profiter pleinement de l’application.';

  @override
  String get keyInstructionsPrivacy => 'L’application ne peut consulter que les informations sélectionnées. Elle ne peut pas modifier votre compte et les informations récupérées restent sur votre téléphone sans être partagées.';

  @override
  String get keyInstructionsFinish => 'Une fois la clé API créée, copiez-la dans l’application ou scannez le code QR.';

  @override
  String get searchItems => 'Rechercher des objets';

  @override
  String get itemSearchHint => 'Nom ou ID de l’objet';

  @override
  String get itemSearchPrompt => 'Saisissez le nom ou l’ID d’un objet pour le chercher dans la banque, les matériaux et les personnages.';

  @override
  String get itemSearchNoMatches => 'Aucun objet correspondant.';

  @override
  String get itemSearchNoMatchesIncomplete => 'Aucun résultat dans les objets consultés jusqu’ici. La recherche est incomplète.';

  @override
  String itemSearchLoading(String locations) {
    return 'Chargement en cours : $locations';
  }

  @override
  String itemSearchUnavailable(String locations) {
    return 'Chargement impossible : $locations';
  }

  @override
  String itemSearchNoPermission(String locations) {
    return 'Non consulté (autorisation manquante dans la clé API) : $locations';
  }

  @override
  String get itemSearchMissingDetails => 'Certains détails d’objets sont indisponibles. Cherchez ces objets par ID.';

  @override
  String itemSearchQuantity(int count) {
    return 'Quantité : $count';
  }

  @override
  String unknownItem(int id) {
    return 'Objet $id';
  }

  @override
  String characterInventory(String name) {
    return '$name : inventaire';
  }

  @override
  String characterEquipment(String name) {
    return '$name : équipement';
  }

  @override
  String get farmTracking => 'Suivi du farm';

  @override
  String get farmIntro => 'Affiche la variation nette de vos objets et monnaies entre deux relevés de la banque, des matériaux, des personnages et du portefeuille. Les achats, les dépenses et les déplacements ailleurs comptent aussi. Les gains du comptoir comptent une fois récupérés. L\'API du jeu peut avoir quelques minutes de retard. La session est enregistrée sur cet appareil jusqu\'à la suivante.';

  @override
  String get farmStart => 'Démarrer la session';

  @override
  String get farmCompare => 'Comparer maintenant';

  @override
  String get farmNewSession => 'Nouvelle session';

  @override
  String get farmDiscardConfirm => 'Abandonner la session de farm en cours ?';

  @override
  String farmStartedAt(String time) {
    return 'Début : $time';
  }

  @override
  String farmComparedAt(String time) {
    return 'Comparaison : $time';
  }

  @override
  String get farmNoChanges => 'Aucun changement détecté.';

  @override
  String farmNotCompared(String locations) {
    return 'Non comparé : $locations';
  }

  @override
  String get farmReadFailed => 'Impossible de lire vos objets et monnaies. Veuillez réessayer.';

  @override
  String get farmNoPermission => 'Le suivi du farm nécessite l\'autorisation « inventories » sur votre clé API.';

  @override
  String get farmCurrencies => 'Monnaies';

  @override
  String get farmItems => 'Objets';

  @override
  String farmUnknownCurrency(int id) {
    return 'Monnaie $id';
  }

  @override
  String get legendaryArmory => 'Arsenal légendaire';

  @override
  String legendaryArmoryUnlocked(int unlocked, int total) {
    return '$unlocked sur $total débloqués';
  }

  @override
  String get legendaryArmoryHint => 'Seuls les objets légendaires ajoutés à l\'arsenal comptent comme débloqués.';

  @override
  String get legendaryArmoryNoPermission => 'L\'arsenal légendaire nécessite les permissions « inventories » et « unlocks » sur votre clé API.';

  @override
  String get errorLoadingLegendaryArmory => 'Une erreur s\'est produite lors du chargement de l\'arsenal légendaire';

  @override
  String get legendaryArmoryMissingDetails => 'Certains détails d\'objets sont indisponibles.';

  @override
  String get legendaryUnlocked => 'Débloqué';

  @override
  String get legendaryMissing => 'Non débloqué';

  @override
  String get legendaryWeapons => 'Armes';

  @override
  String get legendaryHeavyArmor => 'Armure lourde';

  @override
  String get legendaryMediumArmor => 'Armure intermédiaire';

  @override
  String get legendaryLightArmor => 'Armure légère';

  @override
  String get legendaryBackItems => 'Objets de dos';

  @override
  String get legendaryTrinkets => 'Colifichets';

  @override
  String get legendaryUpgrades => 'Runes, cachets et reliques';

  @override
  String get legendaryOther => 'Autres';

  @override
  String get legendarySourceWvw => 'McM';

  @override
  String get legendarySourcePvp => 'JcJ';

  @override
  String get legendarySourceOpenWorld => 'Monde ouvert';

  @override
  String get legendarySourceFractals => 'Fractales';
}
