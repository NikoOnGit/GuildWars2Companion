import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/event/bloc/notification_bloc.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:intl/intl.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class EventNotificationList extends StatefulWidget {
  final String? eventId;

  EventNotificationList({this.eventId});

  @override
  _EventNotificationListState createState() => _EventNotificationListState();
}

class _EventNotificationListState extends State<EventNotificationList> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();

    BlocProvider.of<NotificationBloc>(
      context,
    ).add(RemoveExpiredNotificationsEvent());

    _timer = Timer.periodic(
      Duration(seconds: 10),
      (Timer timer) => BlocProvider.of<NotificationBloc>(
        context,
      ).add(RemoveExpiredNotificationsEvent()),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocBuilder<ConfigurationBloc, ConfigurationState>(
      builder: (context, state) {
        final DateFormat timeFormat = state.configuration.timeNotation24Hours
            ? DateFormat.Hm()
            : DateFormat.jm();

        return BlocConsumer<NotificationBloc, NotificationState>(
          listenWhen: (previous, current) => current is NotificationErrorState,
          listener: (context, state) {
            if (state is NotificationErrorState) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is ScheduledNotificationsState) {
              final scheduledNotifications = widget.eventId == null
                  ? state.scheduledNotifications
                  : state.scheduledNotifications
                        .where((n) => n.eventId == widget.eventId)
                        .toList();

              if (scheduledNotifications.isEmpty) {
                if (widget.eventId == null) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8.0),
                    child: Column(
                      children: [
                        FaIcon(FontAwesomeIcons.bellSlash, size: 28),
                        Text(
                          strings.noScheduledNotifications,
                          style: Theme.of(context).textTheme.displayMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    strings.noEventNotifications,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return Column(
                children: scheduledNotifications
                    .map(
                      (n) => _NotificationRow(
                        notification: n,
                        timeFormat: timeFormat,
                      ),
                    )
                    .toList(),
              );
            }

            return CircularProgressIndicator();
          },
        );
      },
    );
  }
}

class _NotificationRow extends StatelessWidget {
  final ScheduledNotification notification;
  final DateFormat timeFormat;

  _NotificationRow({required this.notification, required this.timeFormat});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final time = timeFormat.format(notification.spawnDateTime);
    final when = notification.type == NotificationType.DAILY
        ? time
        : '${DateFormat('yyyy-MM-dd').format(notification.spawnDateTime)} $time';
    final description = notification.offset.inMinutes > 0
        ? strings.notificationBefore(notification.offset.inMinutes, when)
        : strings.notificationAt(when);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(strings.removeScheduledNotification),
              content: Text(strings.removeScheduledNotificationConfirmation),
              actions: <Widget>[
                TextButton(
                  child: Text(strings.cancel, style: TextStyle(fontSize: 18.0)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                TextButton(
                  child: Text(strings.remove, style: TextStyle(fontSize: 18.0)),
                  onPressed: () async {
                    Navigator.of(context).pop();

                    BlocProvider.of<NotificationBloc>(
                      context,
                    ).add(RemoveScheduledNotificationEvent(notification.id));
                  },
                ),
              ],
            );
          },
        ),
        //
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
          child: Row(
            children: [
              if (notification.type == NotificationType.DAILY)
                Container(width: 28, child: Icon(Icons.repeat, size: 28))
              else
                Container(
                  width: 28,
                  child: FaIcon(FontAwesomeIcons.solidBell, size: 20),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
              FaIcon(FontAwesomeIcons.trash, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
