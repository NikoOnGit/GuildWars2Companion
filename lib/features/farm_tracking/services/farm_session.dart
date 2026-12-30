import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/farm_tracking/models/farm_snapshot.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The saved snapshots of one farming session.
typedef FarmSession = ({FarmSnapshot start, FarmSnapshot? end});

/// Stores one session per account. Only IDs, amounts, times and the account name
/// are saved. The name links the data to saved API keys, so it can be deleted.
class FarmSessionService {
  static const _version = 1;
  static const _prefix = 'farm_session_';

  const FarmSessionService();

  String _key(String accountId) => '$_prefix$accountId';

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

  Future<void> save(
    String accountId,
    String accountName,
    FarmSession session,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final end = session.end;
      await prefs.setString(
        _key(accountId),
        jsonEncode({
          'version': _version,
          'account': accountName,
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

  /// Unlike [delete], this throws on failure so that the key is not removed
  /// while its data stays behind.
  Future<void> deleteForAccount(String accountName) async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().toList()) {
      if (!key.startsWith(_prefix)) continue;
      // Data without a readable owner is deleted rather than left behind.
      final owner = _owner(prefs, key);
      if (owner != null && owner != accountName) continue;
      if (!await prefs.remove(key)) {
        throw StateError('Unable to delete farm tracking data');
      }
    }
  }

  String? _owner(SharedPreferences prefs, String key) {
    try {
      final json = jsonDecode(prefs.getString(key)!) as Map<String, dynamic>;
      return json['account'] as String?;
    } catch (_) {
      return null;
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
