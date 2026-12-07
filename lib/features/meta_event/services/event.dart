import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';

class EventService {
  List<MetaEventSequence> _metaEvents;

  Future<List<MetaEventSequence>> getMetaEvents() async {
    return _metaEvents
      .map((m) => MetaEventSequence.copy(m))
      .toList();
  }
}