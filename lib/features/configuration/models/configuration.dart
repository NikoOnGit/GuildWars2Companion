import 'package:material_ui/material_ui.dart';

class Configuration {
  ThemeMode themeMode;
  String language;
  bool timeNotation24Hours;

  Configuration({
    required this.themeMode,
    required this.language,
    required this.timeNotation24Hours,
  });
}
