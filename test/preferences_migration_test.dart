import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads and updates existing account and configuration preferences',
      () async {
    SharedPreferences.setMockInitialValues({
      'token': 'old-test-token',
      'configuration_theme': ThemeMode.dark.index,
      'configuration_lang': 'de',
      'configuration_time24': false,
      'favorite_achievements': ['123'],
    });

    final tokenService = TokenService();
    final configuration = ConfigurationService();
    await configuration.loadConfiguration();

    expect(await tokenService.getToken(), 'old-test-token');
    expect(await tokenService.tokenPresent(), isTrue);
    expect(configuration.themeMode, ThemeMode.dark);
    expect(configuration.language, 'de');
    expect(configuration.timeNotation24Hours, isFalse);

    await tokenService.setToken('new-test-token');
    await configuration.changeLanguage('fr');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('token'), 'new-test-token');
    expect(prefs.getString('configuration_lang'), 'fr');
    expect(prefs.getStringList('favorite_achievements'), ['123']);

    await tokenService.removeToken();
    expect(await tokenService.tokenPresent(), isFalse);
    expect(await tokenService.getToken(), isNull);
  });
}
