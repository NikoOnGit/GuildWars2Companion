import 'package:guildwars2_companion/features/event/models/event_segment.dart';

class MetaEventSequence {
  String? id;
  String name;
  String? region;
  Duration offset;
  List<MetaEventSegment> segments;

  MetaEventSequence({
    this.id,
    required this.name,
    this.region,
    required this.segments,
    this.offset = Duration.zero,
  });

  MetaEventSequence.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String?,
      name = json['name'] as String,
      region = json['region'] as String?,
      offset = Duration(minutes: json['offsetInMinutes'] as int),
      segments = (json['segments'] as List)
          .map((j) => MetaEventSegment.fromJson(j))
          .toList();
}
