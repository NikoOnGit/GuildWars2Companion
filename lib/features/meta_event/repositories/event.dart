import 'package:guildwars2_companion/features/event/models/event_segment.dart';
import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';
import 'package:guildwars2_companion/features/meta_event/services/event.dart';

class MetaEventRepository {
  final EventService eventService;

  MetaEventRepository({required this.eventService});

  Future<List<MetaEventSequence>> getMetaEvents() async {
    List<MetaEventSequence> events = await eventService.getMetaEvents();

    events.forEach((event) {
      event.segments.forEach((segment) {
        segment.time = null;
        segment.times = [];
      });

      processMetaEventSequence(event);
    });

    return events;
  }

  void processMetaEventSequence(MetaEventSequence sequence, {DateTime? now}) {
    if (sequence.segments.isEmpty ||
        sequence.segments.any((segment) => segment.duration <= Duration.zero)) {
      throw StateError('Invalid event schedule: ${sequence.name}');
    }
    sequence.segments.forEach((segment) {
      segment.time = null;
      segment.times = [];
    });

    final utcNow = (now ?? DateTime.now()).toUtc();
    DateTime offset = DateTime.utc(
      utcNow.year,
      utcNow.month,
      utcNow.day,
    ).subtract(sequence.offset);

    while (_getDayValue(offset) <= _getDayValue(utcNow)) {
      sequence.segments.forEach((segment) {
        if (_getDayValue(offset) > _getDayValue(utcNow)) {
          return;
        }

        segment.times.add(offset);
        offset = offset.add(segment.duration);
      });
    }

    sequence.segments.forEach((segment) {
      if (segment.times.isEmpty) {
        return;
      }

      List<MetaEventSegment> duplicates = sequence.segments
          .where(
            (s) =>
                s.id == segment.id &&
                s != segment &&
                s.duration.inMinutes == segment.duration.inMinutes,
          )
          .toList();

      if (duplicates.isNotEmpty) {
        duplicates.forEach((d) {
          segment.times.addAll(d.times);
          d.times = [];
        });

        segment.times.sort((a, b) => a.compareTo(b));
      }

      segment.time = segment.times.firstWhere(
        (t) => t.add(segment.duration).isAfter(utcNow),
        orElse: () => segment.times
            .map((t) => t.add(const Duration(days: 1)))
            .firstWhere((t) => t.add(segment.duration).isAfter(utcNow)),
      );
    });

    sequence.segments.removeWhere((s) => s.times.isEmpty);

    sequence.segments.sort((a, b) => a.time!.compareTo(b.time!));

    sequence.segments.forEach((s) {
      s.times.removeWhere((t) => t.day != utcNow.day);
      s.time = s.time!.toLocal();
      s.times = s.times.map((s) => s.toLocal()).toList();
    });
  }

  int _getDayValue(DateTime date) {
    return DateTime.utc(
          date.year,
          date.month,
          date.day,
        ).millisecondsSinceEpoch ~/
        86400000;
  }
}
