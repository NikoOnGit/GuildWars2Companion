import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/event/models/event_segment.dart';
import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';
import 'package:guildwars2_companion/features/meta_event/repositories/event.dart';
import 'package:guildwars2_companion/features/meta_event/services/event.dart';

class _EventService extends EventService {
  _EventService(this.events);
  final List<MetaEventSequence> events;

  @override
  Future<List<MetaEventSequence>> getMetaEvents() async => events;
}

main() {
  group('Event Timers', () {
    test('Meta requested', () async {
      final eventService = _EventService([
        MetaEventSequence(
          id: 'test',
          name: 'Test Meta Event',
          region: 'test',
          segments: [
            MetaEventSegment(
              duration: Duration(hours: 1),
              id: 'test_event',
              name: 'Test Event',
            ),
            MetaEventSegment(
              duration: Duration(hours: 1),
              id: 'test_event_2',
              name: 'Test Event2',
            ),
          ],
        ),
        MetaEventSequence(
          id: 'test2',
          name: 'Test Meta Event2',
          region: 'test',
          segments: [
            MetaEventSegment(
              duration: Duration(hours: 1),
              id: 'test_2_event',
              name: 'Test Event',
            ),
            MetaEventSegment(
              duration: Duration(hours: 1),
              id: 'test_2_event_2',
              name: 'Test Event2',
            ),
          ],
        ),
      ]);

      final eventRepository = MetaEventRepository(eventService: eventService);

      final metaEventSequences = await eventRepository.getMetaEvents();

      expect(metaEventSequences, hasLength(2));

      for (MetaEventSequence sequence in metaEventSequences) {
        expect(sequence.segments, hasLength(2));

        for (MetaEventSegment segment in sequence.segments) {
          expect(segment.times, hasLength(12));
          expect(segment.time, isNotNull);
        }
      }
    });

    test('Removes offset times', () async {
      final eventService = _EventService([
        MetaEventSequence(
          id: 'test',
          name: 'Test Meta Event',
          region: 'test',
          offset: Duration(hours: 3),
          segments: [
            MetaEventSegment(
              duration: Duration(hours: 1),
              id: 'test_event',
              name: 'Test Event',
            ),
          ],
        ),
      ]);

      final eventRepository = MetaEventRepository(eventService: eventService);

      final metaEventSequences = await eventRepository.getMetaEvents();

      expect(metaEventSequences, hasLength(1));
      expect(metaEventSequences.first.segments, hasLength(1));
      expect(metaEventSequences.first.segments.first.times, hasLength(24));
      expect(metaEventSequences.first.segments.first.time, isNotNull);
    });

    test('an expired phase before midnight advances past the current day', () {
      final sequence = MetaEventSequence(
        name: 'Late event',
        offset: const Duration(minutes: 30),
        segments: [
          MetaEventSegment(id: 'event', duration: const Duration(minutes: 10)),
          MetaEventSegment(duration: const Duration(minutes: 1430)),
        ],
      );
      final repository = MetaEventRepository(eventService: _EventService([]));
      repository.processMetaEventSequence(
        sequence,
        now: DateTime.utc(2026, 12, 31, 23, 59),
      );
      final event = sequence.segments.singleWhere((s) => s.id == 'event');
      expect(event.time!.toUtc(), DateTime.utc(2027, 1, 1, 23, 30));
      expect(event.times.map((t) => t.toUtc()), [
        DateTime.utc(2026, 12, 31, 23, 30),
      ]);
    });
  });
}
