import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/event/bloc/notification_bloc.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:guildwars2_companion/features/event/repositories/notification.dart';
import 'package:guildwars2_companion/features/event/services/notification.dart';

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

void main() {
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
