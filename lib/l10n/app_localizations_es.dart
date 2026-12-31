// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get home => 'Inicio';

  @override
  String get characters => 'Personajes';

  @override
  String get bank => 'Banco';

  @override
  String get trading => 'Comercio';

  @override
  String get progression => 'Progreso';

  @override
  String get theme => 'Tema';

  @override
  String get scheduledNotifications => 'Notificaciones programadas';

  @override
  String get languageSettings => 'Idioma de la aplicación, la API y la wiki';

  @override
  String get appTranslationIncomplete => 'La traducción de la aplicación está en curso. Algunos textos siguen en inglés.';

  @override
  String get timeNotation => 'Formato de hora';

  @override
  String get caching => 'Caché';

  @override
  String get faq => 'Preguntas frecuentes';

  @override
  String get changelog => 'Registro de cambios';

  @override
  String get viewProject => 'Ver el proyecto en GitHub';

  @override
  String get enjoyingApp => '¿Te gusta la aplicación?';

  @override
  String get reviewApp => 'Valorar la aplicación';

  @override
  String reviewOnStore(String store) {
    return '¡Valora la aplicación en $store!';
  }

  @override
  String get eventTimerThanks => 'Gracias a la wiki de Guild Wars 2 y a GW2.Ninja por los temporizadores de eventos.';

  @override
  String versionBuild(String version, String build) {
    return 'Versión $version - Compilación $build';
  }

  @override
  String get changeLanguage => 'Cambiar idioma';

  @override
  String get changeLanguageConfirmation => '¿Cambiar el idioma de la aplicación, la API y la wiki? Se borrarán los datos en caché y será necesario reiniciar la aplicación para los datos de la API.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get lightTheme => 'Claro';

  @override
  String get darkTheme => 'Oscuro';

  @override
  String get systemTheme => 'Usar el tema del sistema';

  @override
  String get hours24 => '24 horas';

  @override
  String get hours12 => '12 horas';

  @override
  String get wizardsVault => 'Cámara del Brujo';

  @override
  String get daily => 'Diario';

  @override
  String get weekly => 'Semanal';

  @override
  String get special => 'Especial';

  @override
  String get vaultPermission => 'La Cámara del Brujo requiere una clave de API con permisos de cuenta y progreso.';

  @override
  String get apiKeyInvalid => 'La clave de API no es válida o ha caducado.';

  @override
  String get apiPermissionsMissing => 'La clave de API no tiene los permisos necesarios.';

  @override
  String get vaultLoadFailed => 'No se han podido cargar los objetivos de la Cámara del Brujo. Inténtalo de nuevo.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get noObjectives => 'No hay objetivos disponibles en este momento.';

  @override
  String get refresh => 'Actualizar';

  @override
  String get overallProgress => 'Progreso general';

  @override
  String astralItem(int amount, int item) {
    return '$amount de reconocimiento astral - Objeto $item';
  }

  @override
  String astralTrack(String track, int amount) {
    return '$track - $amount de reconocimiento astral';
  }

  @override
  String get claimed => 'Recogido';

  @override
  String get readyToClaim => 'Listo para recoger';

  @override
  String get inProgress => 'En curso';

  @override
  String get welcome => 'Te damos la bienvenida, ';

  @override
  String get playtime => 'Tiempo de juego';

  @override
  String get masteryLevel => 'Nivel de dominio';

  @override
  String get achievements => 'Logros';

  @override
  String get wallet => 'Monedero';

  @override
  String get worldBosses => 'Jefes de mundo';

  @override
  String get metaEvents => 'Metaeventos';

  @override
  String get raids => 'Incursiones';

  @override
  String get dungeons => 'Mazmorras';

  @override
  String get birthdayUnavailable => 'Cumpleaños no disponible';

  @override
  String get nextBirthday => 'Próximo cumpleaños';

  @override
  String birthdayNumber(String number) {
    return 'Cumpleaños n.º $number';
  }

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dentro de $days días',
      one: 'Dentro de 1 día',
    );
    return '$_temp0';
  }

  @override
  String characterSummary(int level, String race, String profession) {
    return 'Nivel $level $race $profession';
  }

  @override
  String characterPlaytime(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas de juego',
      one: '1 hora de juego',
    );
    return '$_temp0';
  }

  @override
  String get characterMetadataUnavailable => 'Algunos detalles del título o la profesión no están disponibles.';

  @override
  String get retryCharacterDetails => 'Reintentar detalles de personaje';

  @override
  String get characterUnavailable => 'Personaje no disponible';

  @override
  String characterTitleUnavailable(String id) {
    return 'Título $id no disponible';
  }

  @override
  String get level => 'Nivel';

  @override
  String get deaths => 'Muertes';

  @override
  String get craftingDisciplines => 'Artesanía';

  @override
  String get equipment => 'Equipamiento';

  @override
  String get builds => 'Configuraciones';

  @override
  String get inventory => 'Inventario';

  @override
  String get unnamedEquipmentBuild => 'Plantilla de equipo sin nombre';

  @override
  String get unnamedBuild => 'Configuración sin nombre';

  @override
  String get active => 'Activa';

  @override
  String get buildUnavailable => 'Configuración no disponible';

  @override
  String numberedBuildUnavailable(int number) {
    return 'Configuración $number no disponible';
  }

  @override
  String get someDetailsUnavailable => 'Algunos detalles no están disponibles';

  @override
  String get someItemDetailsUnavailable => 'Algunos detalles de objetos no están disponibles.';

  @override
  String get bagUnavailable => 'Bolsa no disponible';

  @override
  String itemDetailsUnavailable(int id) {
    return 'Objeto $id, detalles no disponibles';
  }

  @override
  String get errorLoadingCharacter => 'Se produjo un error al cargar el personaje';

  @override
  String get errorLoadingCharacters => 'Se produjo un error al cargar los personajes';

  @override
  String get errorLoadingCharacterDetails => 'Se produjo un error al cargar los detalles del personaje';

  @override
  String get errorLoadingEquipmentTab => 'Se produjo un error al cargar la plantilla de equipo';

  @override
  String get errorLoadingBuild => 'Se produjo un error al cargar la configuración';

  @override
  String get checkInternetConnection => 'Comprueba tu conexión a Internet';

  @override
  String get clickToRetry => 'Pulsa aquí para volver a intentarlo';

  @override
  String get materials => 'Materiales';

  @override
  String get sharedInventory => 'Inventario compartido';

  @override
  String get buildStorage => 'Almacenamiento de configuraciones';

  @override
  String bankSlots(int used, int total) {
    return '$used / $total espacios';
  }

  @override
  String get bankMetadataUnavailable => 'Algunos detalles de objetos o categorías del banco no están disponibles.';

  @override
  String get retryBank => 'Volver a cargar el banco';

  @override
  String get buildDetailsUnavailable => 'Algunos detalles de la configuración no están disponibles.';

  @override
  String get retryBuildDetails => 'Reintentar detalles de configuración';

  @override
  String get detailsUnavailable => 'Detalles no disponibles';

  @override
  String get errorLoadingBank => 'Se produjo un error al cargar el banco';

  @override
  String get errorLoadingSharedInventory => 'Se produjo un error al cargar el inventario compartido';

  @override
  String get errorLoadingMaterials => 'Se produjo un error al cargar el depósito de materiales';

  @override
  String get errorLoadingBuildStorage => 'Se produjo un error al cargar las configuraciones guardadas';

  @override
  String get faqProgressQuestion => '¿Por qué son incorrectos mis puntos de logro o mi nivel de dominio?';

  @override
  String get faqProgressAnswer => 'Todos los datos de GW2 Companion proceden de la API oficial de Guild Wars 2.\nActualmente faltan algunos logros y dominios en la API, por lo que los totales pueden diferir de los del juego.\nCuando ArenaNet añada los logros y dominios que faltan a la API, deberían aparecer automáticamente en la aplicación.';

  @override
  String get noScheduledNotifications => 'No hay notificaciones programadas';

  @override
  String get noEventNotifications => 'No hay notificaciones programadas para este evento';

  @override
  String notificationBefore(int minutes, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos antes de $when',
      one: '1 minuto antes de $when',
    );
    return '$_temp0';
  }

  @override
  String notificationAt(String when) {
    return 'Al comenzar: $when';
  }

  @override
  String get removeScheduledNotification => 'Eliminar notificación programada';

  @override
  String get removeScheduledNotificationConfirmation => '¿Quieres eliminar esta notificación programada?';

  @override
  String get remove => 'Eliminar';

  @override
  String get cachedAchievements => 'Logros en caché';

  @override
  String get cachedItems => 'Objetos en caché';

  @override
  String get cachedSkins => 'Apariencias en caché';

  @override
  String get cachedMinis => 'Miniaturas en caché';

  @override
  String get cachedSkills => 'Habilidades en caché';

  @override
  String get cachedTraits => 'Rasgos en caché';

  @override
  String get clearCache => 'Vaciar caché';

  @override
  String get clearingCache => 'Vaciando caché...';

  @override
  String get confirmClearCache => '¿Quieres vaciar la caché?';

  @override
  String get loading => 'Cargando...';

  @override
  String get error => 'Error';

  @override
  String get cacheExplanation => 'La caché permite que GW2 Companion cargue más rápido, ahorre datos y reduzca posibles errores de conexión.\nSolo se guardan datos principalmente estáticos, como logros y objetos; no se guarda el progreso.\nSi los datos guardados causan problemas, por ejemplo si están desactualizados, prueba a vaciar la caché.';

  @override
  String get tradingPost => 'Bazar';

  @override
  String get buying => 'Compras';

  @override
  String get selling => 'Ventas';

  @override
  String get bought => 'Comprado';

  @override
  String get sold => 'Vendido';

  @override
  String get deliveryUnavailable => 'Entrega no disponible.';

  @override
  String get transactionsUnavailable => 'Transacciones no disponibles.';

  @override
  String get noItemsFound => 'No se encontraron objetos';

  @override
  String get retry => 'Reintentar';

  @override
  String itemUnavailable(int id) {
    return 'Objeto $id (detalles no disponibles)';
  }

  @override
  String get errorLoadingTradingPost => 'Se produjo un error al cargar el bazar';

  @override
  String get deliveryItems => 'Objetos: ';

  @override
  String get deliveryFunds => 'Fondos: ';

  @override
  String deliveryItemUnavailable(int id, int count) {
    return 'Objeto $id\nCantidad: $count\nDetalles no disponibles';
  }

  @override
  String get buyers => 'Compradores';

  @override
  String get sellers => 'Vendedores';

  @override
  String get noOrdersFound => 'No se encontraron pedidos';

  @override
  String quantityOrdered(String quantity) {
    return '$quantity pedidos';
  }

  @override
  String quantityAvailable(String quantity) {
    return '$quantity disponibles';
  }

  @override
  String get errorLoadingListings => 'Se produjo un error al cargar las ofertas';

  @override
  String get storedKeyMissing => 'Falta la clave de API guardada';

  @override
  String accountApiError(String message) {
    return 'Error de API: $message';
  }

  @override
  String get networkError => 'Error de red';

  @override
  String get apiKeyAdded => 'Clave de API añadida';

  @override
  String get apiKeyRemoved => 'Clave de API eliminada';

  @override
  String get errorLoadingSavedAccounts => 'Se produjo un error al cargar las cuentas guardadas';

  @override
  String get masteries => 'Dominios';

  @override
  String get favoriteAchievements => 'Logros favoritos';

  @override
  String get masteriesUnavailable => 'Los dominios no están disponibles.';

  @override
  String get achievementsUnavailable => 'Los logros no están disponibles.';

  @override
  String get errorLoadingProgression => 'Se ha producido un error al cargar el progreso';

  @override
  String get masteryProgressUnavailable => 'El progreso de dominio no está disponible.';

  @override
  String get retryMasteries => 'Volver a cargar dominios';

  @override
  String get masteryNoLongerAvailable => 'Este dominio ya no está disponible.';

  @override
  String get masteryLevelNoLongerAvailable => 'Este nivel de dominio ya no está disponible.';

  @override
  String get errorLoadingMasteries => 'Se produjo un error al cargar los dominios';

  @override
  String get completed => 'Completado';

  @override
  String get description => 'Descripción';

  @override
  String get region => 'Región';

  @override
  String get masteryPoints => 'Puntos de dominio';

  @override
  String get experience => 'Experiencia';

  @override
  String get enterKeyQr => 'Introducir clave de API mediante código QR';

  @override
  String get enterKeyText => 'Introducir clave de API como texto';

  @override
  String get getApiKey => '¿Cómo obtengo una clave de API?';

  @override
  String get settings => 'Configuración';

  @override
  String get addApiKeyTitle => 'Añade tu clave de API de Guild Wars 2';

  @override
  String get apiKey => 'Clave de API';

  @override
  String get add => 'Añadir';

  @override
  String get noApiKeys => 'No se han encontrado claves de API';

  @override
  String get addKeyHint => 'Añade una con el botón de la esquina inferior derecha.';

  @override
  String get scanQrCode => 'Escanea tu código QR';

  @override
  String get cameraWaiting => '¿Tarda demasiado? Es posible que la aplicación no tenga permiso para usar la cámara.';

  @override
  String get cameraUnavailable => 'La cámara no está disponible. Comprueba el permiso de cámara e inténtalo de nuevo.';

  @override
  String get checkingApiKey => 'Comprobando la clave de API...';

  @override
  String get dateUnavailable => 'Fecha no disponible';

  @override
  String dateAdded(String date) {
    return 'Añadida: $date';
  }

  @override
  String get keyInstructionsIntro => 'Para usar Guild Wars 2 Companion, debes generar una clave de API personal en el sitio web de ArenaNet:';

  @override
  String get instructions => 'Instrucciones';

  @override
  String get keyInstructionsCreate => 'En la página indicada, pulsa «Nueva clave» para generar una clave.';

  @override
  String get keyInstructionsPermissions => 'En la siguiente página, introduce un nombre para la clave y selecciona a qué información podrá acceder la aplicación.';

  @override
  String get keyInstructionsRecommendation => 'Recomendamos seleccionar todas las opciones para obtener la mejor experiencia.';

  @override
  String get keyInstructionsPrivacy => 'La aplicación solo puede consultar la información seleccionada. No puede modificar tu cuenta y la información obtenida permanecerá en tu teléfono sin compartirse.';

  @override
  String get keyInstructionsFinish => 'Cuando hayas creado la clave de API, cópiala y pégala en la aplicación o escanea el código QR.';

  @override
  String get searchItems => 'Buscar objetos';

  @override
  String get itemSearchHint => 'Nombre o ID del objeto';

  @override
  String get itemSearchPrompt => 'Escribe el nombre o la ID de un objeto para buscarlo en el banco, los materiales y los personajes.';

  @override
  String get itemSearchNoMatches => 'No se han encontrado objetos.';

  @override
  String get itemSearchNoMatchesIncomplete => 'No hay coincidencias en los objetos consultados hasta ahora. La búsqueda está incompleta.';

  @override
  String itemSearchLoading(String locations) {
    return 'Cargando: $locations';
  }

  @override
  String itemSearchUnavailable(String locations) {
    return 'No se ha podido cargar: $locations';
  }

  @override
  String itemSearchNoPermission(String locations) {
    return 'No consultado (falta un permiso de la clave de API): $locations';
  }

  @override
  String get itemSearchMissingDetails => 'Faltan detalles de algunos objetos. Búscalos por ID.';

  @override
  String itemSearchQuantity(int count) {
    return 'Cantidad: $count';
  }

  @override
  String unknownItem(int id) {
    return 'Objeto $id';
  }

  @override
  String characterInventory(String name) {
    return '$name: inventario';
  }

  @override
  String characterEquipment(String name) {
    return '$name: equipamiento';
  }

  @override
  String get farmTracking => 'Seguimiento de farmeo';

  @override
  String get farmIntro => 'Muestra el cambio neto de objetos y monedas entre dos capturas de tu banco, materiales, personajes y cartera. Las compras, el gasto y el traslado a otros lugares también cuentan. Las ganancias del bazar cuentan cuando las recoges. La API del juego puede tardar unos minutos en reflejar los cambios. La sesión se guarda en este dispositivo hasta que empieces una nueva.';

  @override
  String get farmStart => 'Iniciar sesión de farmeo';

  @override
  String get farmCompare => 'Comparar ahora';

  @override
  String get farmNewSession => 'Nueva sesión';

  @override
  String get farmDiscardConfirm => '¿Descartar la sesión de farmeo actual?';

  @override
  String farmStartedAt(String time) {
    return 'Inicio: $time';
  }

  @override
  String farmComparedAt(String time) {
    return 'Comparación: $time';
  }

  @override
  String get farmNoChanges => 'No se han encontrado cambios.';

  @override
  String farmNotCompared(String locations) {
    return 'No comparado: $locations';
  }

  @override
  String get farmReadFailed => 'No se han podido leer tus objetos ni monedas. Inténtalo de nuevo.';

  @override
  String get farmNoPermission => 'El seguimiento de farmeo necesita el permiso «inventories» en tu clave API.';

  @override
  String get farmCurrencies => 'Monedas';

  @override
  String get farmItems => 'Objetos';

  @override
  String farmUnknownCurrency(int id) {
    return 'Moneda $id';
  }

  @override
  String get legendaryArmory => 'Armería legendaria';

  @override
  String legendaryArmoryUnlocked(int unlocked, int total) {
    return '$unlocked de $total desbloqueados';
  }

  @override
  String get legendaryArmoryHint => 'Solo los objetos legendarios añadidos a la armería cuentan como desbloqueados.';

  @override
  String get legendaryArmoryNoPermission => 'La armería legendaria necesita los permisos «inventories» y «unlocks» en tu clave de API.';

  @override
  String get errorLoadingLegendaryArmory => 'Se ha producido un error al cargar la armería legendaria';

  @override
  String get legendaryArmoryMissingDetails => 'Algunos detalles de objetos no están disponibles.';

  @override
  String get legendaryUnlocked => 'Desbloqueado';

  @override
  String get legendaryMissing => 'No desbloqueado';

  @override
  String get legendaryWeapons => 'Armas';

  @override
  String get legendaryHeavyArmor => 'Armadura pesada';

  @override
  String get legendaryMediumArmor => 'Armadura intermedia';

  @override
  String get legendaryLightArmor => 'Armadura ligera';

  @override
  String get legendaryBackItems => 'Objetos de espalda';

  @override
  String get legendaryTrinkets => 'Abalorios';

  @override
  String get legendaryUpgrades => 'Runas, sellos y reliquias';

  @override
  String get legendaryOther => 'Otros';

  @override
  String get legendarySourceWvw => 'McM';

  @override
  String get legendarySourcePvp => 'JcJ';

  @override
  String get legendarySourceOpenWorld => 'Mundo abierto';

  @override
  String get legendarySourceFractals => 'Fractales';
}
