import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/core/widgets/header.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class FakeUrlLauncher extends UrlLauncherPlatform {
  bool available = true;
  bool launchSucceeds = true;
  bool throwsPlatformException = false;
  final List<String> checked = [];
  final List<String> launched = [];
  late LaunchOptions lastOptions;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async {
    checked.add(url);
    return available;
  }

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    lastOptions = options;
    if (throwsPlatformException) {
      throw PlatformException(code: 'launch_failed');
    }
    return launchSucceeds;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late UrlLauncherPlatform original;
  late FakeUrlLauncher launcher;

  setUp(() {
    original = UrlLauncherPlatform.instance;
    launcher = FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
  });

  tearDown(() {
    UrlLauncherPlatform.instance = original;
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'launches on Android even when the visibility check would fail',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      launcher.available = false;
      const url = 'https://wiki.guildwars2.com/index.php?search=World+boss';
      await Urls.launchUrl(url);

      expect(launcher.checked, isEmpty);
      expect(launcher.launched, [url]);
      expect(
        launcher.lastOptions.mode,
        PreferredLaunchMode.externalApplication,
      );
    },
  );

  testWidgets('wiki search preserves combined activity names', (tester) async {
    final config = ConfigurationBloc(
      configurationRepository: ConfigurationRepository(
        configurationService: ConfigurationService(),
      ),
    );
    addTearDown(config.close);
    const name = "Target Practice & Fly by Night";
    await tester.pumpWidget(
      BlocProvider<ConfigurationBloc>.value(
        value: config,
        child: MaterialApp(
          home: Scaffold(
            body: CompanionHeader(
              color: Colors.orange,
              wikiName: name,
              child: Container(
                color: Colors.blue,
                width: double.infinity,
                height: 100,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    final uri = Uri.parse(launcher.launched.single);
    expect(uri.queryParameters, {'search': name});
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('keeps the platform default for iOS links', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await Urls.launchUrl('https://wiki.guildwars2.com/');

    expect(launcher.lastOptions.mode, PreferredLaunchMode.platformDefault);
  });

  test('reports an unsuccessful launch', () async {
    launcher.launchSucceeds = false;
    const url = 'mailto:example@example.invalid';

    await expectLater(Urls.launchUrl(url), throwsA(isA<UrlLaunchException>()));
    expect(launcher.launched, [url]);
  });

  for (final platformError in [false, true]) {
    testWidgets(
      'wiki launch failure is visible (platform error: $platformError)',
      (tester) async {
        launcher.launchSucceeds = false;
        launcher.throwsPlatformException = platformError;
        final config = ConfigurationBloc(
          configurationRepository: ConfigurationRepository(
            configurationService: ConfigurationService(),
          ),
        );
        addTearDown(config.close);
        await tester.pumpWidget(
          BlocProvider.value(
            value: config,
            child: MaterialApp(
              home: Scaffold(
                body: CompanionHeader(
                  wikiName: 'Test',
                  child: const SizedBox(height: 100),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byType(IconButton));
        await tester.pumpAndSettle();
        expect(find.text('Could not open the wiki.'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
