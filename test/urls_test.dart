import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class FakeUrlLauncher extends UrlLauncherPlatform {
  bool available = true;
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
    return true;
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

  test('launches an available URL', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    const url = 'https://wiki.guildwars2.com/index.php?search=World+boss';
    await Urls.launchUrl(url);

    expect(launcher.checked, [url]);
    expect(launcher.launched, [url]);
    expect(launcher.lastOptions.mode, PreferredLaunchMode.externalApplication);
  });

  test('keeps the platform default for iOS links', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await Urls.launchUrl('https://wiki.guildwars2.com/');

    expect(launcher.lastOptions.mode, PreferredLaunchMode.platformDefault);
  });

  test('reports an unavailable URL without launching it', () async {
    launcher.available = false;
    const url = 'mailto:example@example.invalid';

    await expectLater(Urls.launchUrl(url), throwsA('Could not launch $url'));
    expect(launcher.checked, [url]);
    expect(launcher.launched, isEmpty);
  });
}
