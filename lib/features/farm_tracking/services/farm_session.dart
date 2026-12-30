import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/farm_tracking/models/farm_snapshot.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The saved snapshots of one farming session.
typedef FarmSession = ({FarmSnapshot start, FarmSnapshot? end});

/// Stores one session per account. Only IDs, amounts and times are saved.
class FarmSessionService {
  static const _version = 1;

  String _key(String accountId) => 'farm_session_$accountId';

  /// Returns null if nothing is saved or the data cannot be understood.
  Future<FarmSession?> load(String accountId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key(accountId));
      if (saved == null) return null;
      final json = jsonDecode(saved) as Map<String, dynamic>;
      if (json['version'] != _version) return null;
      final end = json['end'] as Map<String, dynamic>?;
      return (
        start: _decode(json['start'] as Map<String, dynamic>),
        end: end == null ? null : _decode(end),
      );
    } catch (error) {
      debugPrint('Farm session load: ${error.runtimeType}');
      return null;
    }
  }

  Future<void> save(String accountId, FarmSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final end = session.end;
      await prefs.setString(
        _key(accountId),
        jsonEncode({
          'version': _version,
          'start': _encode(session.start),
          if (end != null) 'end': _encode(end),
        }),
      );
    } catch (error) {
      debugPrint('Farm session save: ${error.runtimeType}');
    }
  }

  Future<void> delete(String accountId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(accountId));
    } catch (error) {
      debugPrint('Farm session delete: ${error.runtimeType}');
    }
  }

  Map<String, dynamic> _encode(FarmSnapshot snapshot) => {
    'takenAt': snapshot.takenAt.toUtc().toIso8601String(),
    'counts': {
      for (final MapEntry(key: source, value: counts)
          in snapshot.counts.entries)
        source.name: _encodeCounts(counts),
    },
    if (snapshot.wallet case final wallet?) 'wallet': _encodeCounts(wallet),
  };

  FarmSnapshot _decode(Map<String, dynamic> json) => FarmSnapshot(
    takenAt: DateTime.parse(json['takenAt'] as String).toLocal(),
    counts: {
      for (final MapEntry(key: source, value: counts)
          in (json['counts'] as Map<String, dynamic>).entries)
        SearchSource.values.byName(source): _decodeCounts(counts),
    },
    wallet: json['wallet'] == null ? null : _decodeCounts(json['wallet']),
  );

  Map<String, int> _encodeCounts(Map<int, int> counts) => {
    for (final MapEntry(key: id, value: count) in counts.entries) '$id': count,
  };

  Map<int, int> _decodeCounts(Object? json) => {
    for (final MapEntry(key: id, value: count)
        in (json as Map<String, dynamic>).entries)
      int.parse(id): count as int,
  };
}
