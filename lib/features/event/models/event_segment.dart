import 'package:guildwars2_companion/features/event/models/notification.dart';

class MetaEventSegment {
  String id;
  String name;
  Duration duration;
  List<DateTime> times;
  DateTime? time;
  late EventType type;

  MetaEventSegment({
    required this.id,
    required this.name,
    required this.duration,
    List<DateTime>? times,
    this.time,
  }) : times = times ?? <DateTime>[];

  MetaEventSegment.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      duration = Duration(minutes: json['durationInMinutes'] as int),
      times = <DateTime>[];
}
