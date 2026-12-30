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
}
