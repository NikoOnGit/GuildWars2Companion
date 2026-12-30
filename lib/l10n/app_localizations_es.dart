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
}
