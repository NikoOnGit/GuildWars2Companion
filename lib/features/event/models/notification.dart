class ScheduledNotification {
  late int id;
  NotificationType type;
  String eventId;
  String eventName;
  EventType? eventType;
  late DateTime dateTime;
  DateTime spawnDateTime;
  Duration offset;

  ScheduledNotification({
    required this.type,
    required this.eventId,
    required this.eventName,
    required this.eventType,
    required this.spawnDateTime,
    required this.offset,
  });

  ScheduledNotification.fromDb(Map<String, dynamic> db)
    : id = db['id'] as int,
      type = NotificationType.values[db['type'] as int],
      eventId = db['event_id'] as String,
      eventName = db['event_name'] as String,
      eventType = null,
      dateTime = DateTime.fromMillisecondsSinceEpoch(
        (db['date_time'] as int) * 60000,
      ),
      spawnDateTime = DateTime.fromMillisecondsSinceEpoch(
        (db['spawn_date_time'] as int) * 60000,
      ),
      offset = Duration(minutes: db['offset'] as int);

  Map<String, dynamic> toDb() {
    final Map<String, dynamic> data = new Map<String, dynamic>();

    data['id'] = this.id;
    data['type'] = this.type.index;
    data['event_id'] = this.eventId;
    data['event_name'] = this.eventName;
    data['date_time'] = (this.dateTime.millisecondsSinceEpoch / 60000).floor();
    data['spawn_date_time'] =
        (this.spawnDateTime.millisecondsSinceEpoch / 60000).floor();
    data['offset'] = this.offset.inMinutes;

    return data;
  }
}

enum EventType { WORLD_BOSS, META_EVENT }

enum NotificationType { SINGLE, DAILY }
