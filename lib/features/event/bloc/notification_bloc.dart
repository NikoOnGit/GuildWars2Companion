import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:guildwars2_companion/features/event/repositories/notification.dart';
import 'package:meta/meta.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository notificationRepository;

  NotificationBloc({required this.notificationRepository})
    : super(
        ScheduledNotificationsState(
          notificationRepository.getScheduledNotifications(),
        ),
      ) {
    on<NotificationEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _onEvent(
    NotificationEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      if (event is ScheduleNotificationEvent) {
        emit(LoadingScheduledNotificationsState());
        await notificationRepository.scheduleNotification(event.notification);
        emit(getScheduledNotificationsState());
      } else if (event is RemoveScheduledNotificationEvent) {
        emit(LoadingScheduledNotificationsState());
        await notificationRepository.removeScheduledNotification(event.id);
        emit(getScheduledNotificationsState());
      } else if (event is RemoveExpiredNotificationsEvent) {
        if (await notificationRepository.removeExpiredNotifications()) {
          emit(getScheduledNotificationsState());
        }
      }
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        NotificationErrorState(
          notificationRepository.getScheduledNotifications(),
          'Could not update notifications: $error',
        ),
      );
    }
  }

  ScheduledNotificationsState getScheduledNotificationsState() =>
      ScheduledNotificationsState(
        notificationRepository.getScheduledNotifications(),
      );
}
