import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/widgets/card.dart';
import 'package:guildwars2_companion/features/wizards_vault/models/objectives.dart';
import 'package:guildwars2_companion/features/wizards_vault/pages/wizards_vault.dart';
import 'package:guildwars2_companion/features/wizards_vault/services/wizards_vault.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _response({
  bool special = false,
  List<Map<String, dynamic>>? objectives,
}) => {
  if (!special) ...{
    'meta_progress_current': 2,
    'meta_progress_complete': 4,
    'meta_reward_item_id': 123,
    'meta_reward_astral': 20,
    'meta_reward_claimed': false,
  },
  'objectives':
      objectives ??
      [
        {
          'id': 42,
          'title': 'Complete events',
          'track': 'PvE',
          'acclaim': 10,
          'progress_current': 3,
          'progress_complete': 5,
          'claimed': false,
        },
        {
          'id': 43,
          'title': 'Earn a reward',
          'track': 'WvW',
          'acclaim': 15,
          'progress_current': 1,
          'progress_complete': 1,
          'claimed': false,
        },
      ],
};

class _Adapter implements HttpClientAdapter {
  final List<String> paths = [];
  int status = 200;
  String body = jsonEncode(_response());

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Service extends WizardsVaultService {
  _Service(Dio dio) : super(dio: dio);

  final Map<WizardsVaultPeriod, int> calls = {};
  final Map<WizardsVaultPeriod, int> failures = {};
  final Map<WizardsVaultPeriod, WizardsVaultObjectives> results = {};

  @override
  Future<WizardsVaultObjectives> getObjectives(
    WizardsVaultPeriod period,
  ) async {
    calls[period] = (calls[period] ?? 0) + 1;
    final status = failures[period];
    if (status != null) {
      final request = RequestOptions(
        path: '/account/wizardsvault/${period.name}',
      );
      throw DioException.badResponse(
        statusCode: status,
        requestOptions: request,
        response: Response(requestOptions: request, statusCode: status),
      );
    }
    return results[period] ??
        WizardsVaultObjectives.fromJson(
          _response(special: period == WizardsVaultPeriod.special),
          period,
        );
  }
}

void main() {
  late Dio dio;

  setUp(() => dio = Dio());
  tearDown(() => dio.close());

  test('service reads the account endpoint for each period', () async {
    final adapter = _Adapter();
    dio.options.baseUrl = 'https://example.test';
    dio.options.validateStatus = (status) => status != null && status < 500;
    dio.httpClientAdapter = adapter;
    final service = WizardsVaultService(dio: dio);

    final daily = await service.getObjectives(WizardsVaultPeriod.daily);
    expect(daily.meta!.progressCurrent, 2);
    expect(daily.objectives.first.track, 'PvE');
    expect(daily.objectives.last.claimed, isFalse);
    await service.getObjectives(WizardsVaultPeriod.weekly);
    adapter.body = jsonEncode(_response(special: true));
    final special = await service.getObjectives(WizardsVaultPeriod.special);
    expect(special.meta, isNull);
    expect(adapter.paths, [
      '/account/wizardsvault/daily',
      '/account/wizardsvault/weekly',
      '/account/wizardsvault/special',
    ]);

    for (final status in [401, 403, 503]) {
      adapter.status = status;
      await expectLater(
        service.getObjectives(WizardsVaultPeriod.daily),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'status',
            status,
          ),
        ),
      );
    }
  });

  test('missing required response data is not treated as an empty result', () {
    expect(
      () => WizardsVaultObjectives.fromJson({}, WizardsVaultPeriod.daily),
      throwsA(isA<TypeError>()),
    );
  });

  testWidgets('permissions gate requests', (tester) async {
    final service = _Service(dio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: WizardsVaultPage(
          service: service,
          permissions: const ['account'],
        ),
      ),
    );
    expect(
      find.textContaining('account and progression permissions'),
      findsOneWidget,
    );
    expect(service.calls, isEmpty);
  });

  testWidgets('localizes Vault labels without changing API objective titles', (
    tester,
  ) async {
    final service = _Service(dio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: WizardsVaultPage(
          service: service,
          permissions: const ['account', 'progression'],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gewölbe des Zauberers'), findsOneWidget);
    expect(find.text('Täglich'), findsOneWidget);
    expect(find.text('Complete events'), findsOneWidget);
    expect(find.text('PvE - 10 Astraler Ruhm'), findsOneWidget);
    expect(find.text('1 / 1 - Bereit zum Abholen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('vault tabs and cards remain readable in $brightness mode', (
      tester,
    ) async {
      final service = _Service(dio);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(brightness: brightness),
          home: WizardsVaultPage(
            service: service,
            permissions: const ['account', 'progression'],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.byType(TabBar), matching: find.byType(Material))
            .first,
      );
      double contrast(Color first, Color second) {
        final foreground = Color.alphaBlend(first, second);
        final luminances = [
          foreground.computeLuminance(),
          second.computeLuminance(),
        ]..sort();
        return (luminances.last + 0.05) / (luminances.first + 0.05);
      }

      expect(
        contrast(tabBar.labelColor!, material.color!),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(tabBar.unselectedLabelColor!, material.color!),
        greaterThanOrEqualTo(4.5),
      );
      final card = tester.widget<CompanionCard>(
        find.ancestor(
          of: find.text('Complete events'),
          matching: find.byType(CompanionCard),
        ),
      );
      final title = tester.widget<Text>(find.text('Complete events'));
      expect(card.borderRadius, greaterThan(0));
      expect(
        contrast(title.style!.color!, card.backgroundColor!),
        greaterThanOrEqualTo(4.5),
      );
    });
  }

  testWidgets('shows account objectives and supports independent tabs', (
    tester,
  ) async {
    final service = _Service(dio);
    service.results[WizardsVaultPeriod.special] =
        WizardsVaultObjectives.fromJson(
          _response(special: true, objectives: []),
          WizardsVaultPeriod.special,
        );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: WizardsVaultPage(
          service: service,
          permissions: const ['account', 'progression'],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Complete events'), findsOneWidget);
    expect(find.text('PvE - 10 Astral Acclaim'), findsOneWidget);
    expect(find.text('1 / 1 - Ready to claim'), findsOneWidget);
    expect(find.text('2 / 4 - In progress'), findsOneWidget);

    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(service.calls[WizardsVaultPeriod.weekly], 1);
    await tester.tap(find.text('Special'));
    await tester.pumpAndSettle();
    expect(find.text('No objectives are currently available.'), findsOneWidget);
  });

  testWidgets('unclaimed objectives precede claimed ones in every tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic> objective(String title, bool claimed, int current) => {
      'id': title.hashCode,
      'title': title,
      'track': 'PvE',
      'acclaim': 10,
      'progress_current': current,
      'progress_complete': 1,
      'claimed': claimed,
    };

    final service = _Service(dio);
    void setResults({bool claimReady = false}) {
      for (final period in WizardsVaultPeriod.values) {
        service.results[period] = WizardsVaultObjectives.fromJson(
          _response(
            special: period == WizardsVaultPeriod.special,
            objectives: [
              objective('Claimed first', true, 1),
              objective('Open first', false, 0),
              objective('Claimed second', true, 1),
              objective('Ready to claim', claimReady, 1),
              objective('Open second', false, 0),
            ],
          ),
          period,
        );
      }
    }

    void expectOrder(List<String> titles) {
      final positions = titles
          .map((title) => tester.getTopLeft(find.text(title)).dy)
          .toList();
      expect(positions, orderedEquals([...positions]..sort()));
    }

    setResults();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: WizardsVaultPage(
          service: service,
          permissions: const ['account', 'progression'],
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final tab in ['Daily', 'Weekly', 'Special']) {
      if (tab != 'Daily') {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
      }
      expectOrder([
        'Open first',
        'Ready to claim',
        'Open second',
        'Claimed first',
        'Claimed second',
      ]);
    }
    setResults(claimReady: true);
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expectOrder([
      'Open first',
      'Open second',
      'Claimed first',
      'Claimed second',
      'Ready to claim',
    ]);
  });

  testWidgets('failure is visible and retry reloads only the failed tab', (
    tester,
  ) async {
    final service = _Service(dio);
    service.failures[WizardsVaultPeriod.daily] = 403;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: WizardsVaultPage(
          service: service,
          permissions: const ['account', 'progression'],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('The API key does not have the required permissions.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(find.text('Complete events'), findsOneWidget);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    final dailyCallsBeforeRetry = service.calls[WizardsVaultPeriod.daily]!;
    service.failures.remove(WizardsVaultPeriod.daily);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(service.calls[WizardsVaultPeriod.daily], dailyCallsBeforeRetry + 1);
    expect(find.text('Complete events'), findsOneWidget);
  });

  testWidgets('invalid keys and outages show distinct errors', (tester) async {
    final service = _Service(dio);
    service.failures[WizardsVaultPeriod.daily] = 401;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: WizardsVaultPage(
          service: service,
          permissions: const ['account', 'progression'],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('The API key is invalid or has expired.'), findsOneWidget);
    service.failures[WizardsVaultPeriod.daily] = 503;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(
      find.text("Could not load Wizard's Vault objectives. Please try again."),
      findsOneWidget,
    );
  });
}
