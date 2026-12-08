import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/changelog/bloc/changelog_bloc.dart';
import 'package:guildwars2_companion/features/changelog/models/changelog.dart';
import 'package:guildwars2_companion/features/changelog/repositories/changelog.dart';
import 'package:guildwars2_companion/features/changelog/services/changelog.dart';
import 'package:guildwars2_companion/features/changelog/widgets/changelog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({'lastlaunch_buildnumber': 46});
    PackageInfo.setMockInitialValues(
      appName: 'GW2 Companion',
      packageName: 'com.danielscholte.guildwars2_companion',
      version: '1.7.0-dev.1',
      buildNumber: '47',
      buildSignature: '',
    );
  });

  test(
    'upgrade highlights replace old notes without removing history',
    () async {
      final service = ChangelogService();
      await service.loadChangelogData();

      expect(service.anyNewChanges(), isTrue);
      final highlights = service.getNewFeatures();
      expect(highlights, hasLength(4));
      expect(highlights.any((text) => text.contains("Wizard's Vault")), isTrue);
      expect(highlights, isNot(contains('Added End of Dragons meta events')));
      expect(service.changelog.any((release) => release.build == 46), isTrue);

      await service.saveNewFeaturesSeen();
      final reopened = ChangelogService();
      await reopened.loadChangelogData();
      expect(reopened.anyNewChanges(), isFalse);
      expect(reopened.getNewFeatures(), isEmpty);
    },
  );

  test(
    'only the newest eligible release contributes up to four highlights',
    () {
      final current = Changelog(
        version: 'current',
        build: 47,
        newFeatures: true,
        changes: ['One', 'Two', 'Three', 'Four', 'Extra detail'],
      );
      final service = ChangelogService()
        ..currentBuildNumber = 47
        ..lastLaunchBuildNumber = 0
        ..changelog = [
          Changelog(
            version: 'old',
            build: 46,
            newFeatures: true,
            changes: ['Old highlight'],
          ),
          Changelog(
            version: 'future',
            build: 49,
            newFeatures: true,
            changes: ['Future highlight'],
          ),
          current,
          Changelog(
            version: 'maintenance',
            build: 48,
            changes: ['Maintenance detail'],
          ),
        ];

      expect(service.getNewFeatures(), ['One', 'Two', 'Three', 'Four']);
      service
        ..currentBuildNumber = 48
        ..lastLaunchBuildNumber = 47;
      expect(service.anyNewChanges(), isFalse);
      expect(service.getNewFeatures(), isEmpty);
      service.currentBuildNumber = 49;
      expect(service.anyNewChanges(), isTrue);
      expect(service.getNewFeatures(), ['Future highlight']);
      service.lastLaunchBuildNumber = 50;
      expect(service.anyNewChanges(), isFalse);
    },
  );

  test('an unchanged build does not require release metadata for a popup', () {
    final service = ChangelogService();
    expect(service.anyNewChanges(), isFalse);
    expect(service.getNewFeatures(), isEmpty);
  });

  for (final brightness in Brightness.values) {
    testWidgets('short popup fits small screens in $brightness', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = ChangelogService()
        ..currentBuildNumber = 47
        ..lastLaunchBuildNumber = 46
        ..changelog = [
          Changelog(
            version: 'preview',
            build: 47,
            newFeatures: true,
            changes: [
              "Wizard's Vault daily, weekly and special objectives.",
              'Restored Fractal daily lists.',
              'Clearer mastery regions and improved wallet information.',
              'Improved Android compatibility and event reminders.',
            ],
          ),
        ];
      final repository = ChangelogRepository(changelogService: service);
      final bloc = ChangelogBloc(changelogRepository: repository);
      addTearDown(bloc.close);

      Widget app() => RepositoryProvider.value(
        value: repository,
        child: BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            theme: ThemeData(brightness: brightness),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: Scaffold(body: ChangelogPopup()),
          ),
        ),
      );

      await tester.pumpWidget(app());
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text("What's new"), findsOneWidget);
      expect(find.text('Continue').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text("What's new"), findsNothing);
      expect(service.lastLaunchBuildNumber, 47);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app());
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text("What's new"), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
