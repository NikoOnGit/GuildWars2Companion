import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';

class EventService {
  List<dynamic>? _metaEventsData;

  Future<List<MetaEventSequence>> getMetaEvents() async {
    final data = _metaEventsData ??=
        await Assets.loadDataAsset(Assets.eventTimersMetaEvents) as List;
    return data.map((m) {
      final sequence = MetaEventSequence.fromJson(m);
      if (sequence.id == null ||
          sequence.region == null ||
          sequence.segments.any(
            (segment) => segment.name != null && segment.id == null,
          )) {
        throw StateError('Invalid meta event metadata: ${sequence.name}');
      }
      return sequence;
    }).toList();
  }
}
