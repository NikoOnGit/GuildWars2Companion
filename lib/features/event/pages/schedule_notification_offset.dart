import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/features/event/models/event_segment.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/event/bloc/notification_bloc.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';

class ScheduleNotificationOffsetPage extends StatefulWidget {
  final MetaEventSegment segment;
  final NotificationType notificationType;
  final DateTime spawnDateTime;

  ScheduleNotificationOffsetPage({
    required this.segment,
    required this.notificationType,
    required this.spawnDateTime,
  });

  @override
  _ScheduleNotificationOffsetPageState createState() =>
      _ScheduleNotificationOffsetPageState();
}

class _ScheduleNotificationOffsetPageState
    extends State<ScheduleNotificationOffsetPage> {
  Duration _offset = Duration.zero;

  @override
  Widget build(BuildContext context) {
    List<Duration> durations = [
      Duration.zero,
      Duration(minutes: 5),
      Duration(minutes: 10),
      Duration(minutes: 15),
      Duration(minutes: 20),
      Duration(minutes: 30),
      Duration(minutes: 45),
      Duration(minutes: 60),
    ];

    if (widget.notificationType == NotificationType.SINGLE) {
      DateTime now = DateTime.now();

      durations = durations
          .where((d) => widget.spawnDateTime.subtract(d).isAfter(now))
          .toList();
    }

    return CompanionAccent(
      lightColor: Colors.red,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: 'Choose a notification time',
          color: Colors.red,
        ),
        body: Center(
          child: SingleChildScrollView(
            child: SafeArea(
              top: false,
              left: false,
              right: false,
              child: Column(
                children: durations
                    .map(
                      (d) => RadioListTile(
                        groupValue: _offset,
                        value: d,
                        title: Text(
                          d.inMinutes == 0
                              ? 'At spawn time'
                              : '${d.inMinutes} minutes before spawning',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        onChanged: (d) {
                          if (d != null) setState(() => _offset = d);
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            final id = widget.segment.id;
            final name = widget.segment.name;
            if (id == null || name == null) {
              throw StateError(
                'Cannot schedule a notification for an unnamed event',
              );
            }
            BlocProvider.of<NotificationBloc>(context).add(
              ScheduleNotificationEvent(
                ScheduledNotification(
                  eventId: id,
                  eventName: name,
                  eventType: widget.segment.type,
                  type: widget.notificationType,
                  spawnDateTime: widget.spawnDateTime,
                  offset: _offset,
                ),
              ),
            );

            Navigator.of(context).popUntil(ModalRoute.withName("/event"));
          },
          label: Text('Add notification'),
          icon: FaIcon(FontAwesomeIcons.plus, size: 20.0),
        ),
      ),
    );
  }
}
