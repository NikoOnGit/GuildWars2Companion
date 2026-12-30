import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/event/bloc/notification_bloc.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:guildwars2_companion/features/event/repositories/notification.dart';
import 'package:guildwars2_companion/features/event/services/notification.dart';
import 'package:guildwars2_companion/features/event/widgets/notification_list.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class _Repository extends NotificationRepository {
  _Repository() : super(notificationService: NotificationService());

  final pending = Completer<void>();
  final actions = <String>[];
  bool fail = false;

  @override
  List<ScheduledNotification> getScheduledNotifications() => [];

  @override
  Future<void> scheduleNotification(ScheduledNotification notification) async {
    actions.add('schedule');
    await pending.future;
    if (fail) throw StateError('permission denied');
  }

  @override
  Future<void> removeScheduledNotification(int id) async {
    actions.add('remove');
  }
}

class _ListRepository extends NotificationRepository {
  _ListRepository(this.notifications)
    : super(notificationService: NotificationService());
  final List<ScheduledNotification> notifications;

  @override
  List<ScheduledNotification> getScheduledNotifications() =>
      List.of(notifications);

  @override
  Future<bool> removeExpiredNotifications() async => false;

  @override
  Future<void> removeScheduledNotification(int id) async {
    notifications.removeWhere((notification) => notification.id == id);
  }
}

void main() {
  test('notification descriptions support singular, plural and reordered time', () {
    final english = lookupAppLocalizations(const Locale('en'));
    final chinese = lookupAppLocalizations(const Locale('zh'));
    expect(english.notificationBefore(1, '13:30'), '1 minute before 13:30');
    expect(english.notificationBefore(2, '13:30'), '2 minutes before 13:30');
    expect(chinese.notificationBefore(2, '13:30'), '13:30 前 2 分钟');
  });

  testWidgets(
    'French notifications show localized times and remove only on confirmation',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final service = ConfigurationService();
      await service.loadConfiguration();
      final configuration = ConfigurationBloc(
        configurationRepository: ConfigurationRepository(
          configurationService: service,
        ),
      );
      addTearDown(configuration.close);
      final notification = ScheduledNotification(
        type: NotificationType.DAILY,
        eventId: 'event',
        eventName: 'Event',
        eventType: EventType.WORLD_BOSS,
        spawnDateTime: DateTime(2030, 1, 1, 13, 30),
        offset: const Duration(minutes: 1),
      )..id = 42;
      final repository = _ListRepository([notification]);
      final bloc = NotificationBloc(notificationRepository: repository);
      addTearDown(bloc.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: configuration),
            BlocProvider.value(value: bloc),
          ],
          child: MaterialApp(
            locale: const Locale('fr'),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: EventNotificationList()),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('1 minute avant'), findsOneWidget);
      await tester.tap(find.textContaining('1 minute avant'));
      await tester.pumpAndSettle();
      expect(find.text('Supprimer la notification programmée'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(repository.notifications, hasLength(1));
      await tester.tap(find.textContaining('1 minute avant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(repository.notifications, isEmpty);
      expect(find.text('Aucune notification programmée'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'notification actions are serialized and failures remain visible',
    () async {
      final repository = _Repository()..fail = true;
      final bloc = NotificationBloc(notificationRepository: repository);
      addTearDown(bloc.close);
      final states = <NotificationState>[];
      final subscription = bloc.stream.listen(states.add);
      addTearDown(subscription.cancel);
      bloc.add(
        ScheduleNotificationEvent(
          ScheduledNotification(
            type: NotificationType.SINGLE,
            eventId: 'event',
            eventName: 'Event',
            eventType: EventType.WORLD_BOSS,
            spawnDateTime: DateTime(2030),
            offset: Duration.zero,
          ),
        ),
      );
      bloc.add(RemoveScheduledNotificationEvent(42));
      await Future<void>.delayed(Duration.zero);
      expect(repository.actions, ['schedule']);
      repository.pending.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repository.actions, ['schedule', 'remove']);
      expect(
        states.whereType<NotificationErrorState>().single.message,
        contains('permission denied'),
      );
      expect(states.last, isA<ScheduledNotificationsState>());
    },
  );
}
