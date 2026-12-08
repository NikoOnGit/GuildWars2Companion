import 'package:guildwars2_companion/features/achievement/models/achievement.dart';

class FractalDailies {
  final List<Daily>? today;
  final List<Daily>? tomorrow;

  FractalDailies({required this.today, required this.tomorrow});

  factory FractalDailies.fromJson(Map<String, dynamic> json) {
    List<Daily>? readList(String key) {
      final value = json[key];
      if (value == null) return null;
      if (value is! List) throw FormatException('Invalid fractal $key list');
      return value.map((entry) {
        if (entry is! Map || entry['id'] is! int) {
          throw FormatException('Invalid fractal $key achievement');
        }
        return Daily(id: entry['id'] as int, requiredAccess: []);
      }).toList();
    }

    return FractalDailies(
      today: readList('achievements'),
      tomorrow: readList('tomorrow'),
    );
  }
}

class DailyGroup {
  List<Daily> pve;
  List<Daily> pvp;
  List<Daily> wvw;
  List<Daily> fractals;
  List<Daily> special;

  DailyGroup({
    this.pve = const [],
    this.pvp = const [],
    this.wvw = const [],
    this.fractals = const [],
    this.special = const [],
  });

  factory DailyGroup.fromJson(Map<String, dynamic> json) {
    if (!['pve', 'pvp', 'wvw', 'fractals', 'special'].any(json.containsKey)) {
      throw const FormatException('Missing legacy daily categories');
    }

    List<Daily> readList(String key) {
      if (!json.containsKey(key)) return [];
      final value = json[key];
      if (value is! List) {
        throw FormatException('Invalid legacy daily $key list');
      }
      return value.map((entry) {
        if (entry is! Map<String, dynamic>) {
          throw const FormatException('Invalid legacy daily objective');
        }
        return Daily.fromJson(entry);
      }).toList();
    }

    return DailyGroup(
      pve: readList('pve'),
      pvp: readList('pvp'),
      wvw: readList('wvw'),
      fractals: readList('fractals'),
      special: readList('special'),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['pve'] = this.pve.map((v) => v.toJson()).toList();
    data['pvp'] = this.pvp.map((v) => v.toJson()).toList();
    data['wvw'] = this.wvw.map((v) => v.toJson()).toList();
    data['fractals'] = this.fractals.map((v) => v.toJson()).toList();
    data['special'] = this.special.map((v) => v.toJson()).toList();
    return data;
  }
}

class Daily {
  int id;
  Level? level;
  List<String> requiredAccess;
  Achievement? achievementInfo;

  Daily({required this.id, this.level, required this.requiredAccess});

  factory Daily.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final access = json['required_access'];
    if (id is! int ||
        access is! List ||
        access.any((value) => value is! String)) {
      throw const FormatException('Invalid legacy daily objective');
    }
    final rawLevel = json['level'];
    Level? level;
    if (rawLevel != null) {
      if (rawLevel is! Map<String, dynamic> ||
          rawLevel['min'] is! int ||
          rawLevel['max'] is! int) {
        throw const FormatException('Invalid legacy daily level range');
      }
      level = Level.fromJson(rawLevel);
    }
    return Daily(
      id: id,
      level: level,
      requiredAccess: List<String>.from(access),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['level'] = this.level?.toJson();
    data['required_access'] = this.requiredAccess;
    return data;
  }
}

class Level {
  int min;
  int max;

  Level({required this.min, required this.max});

  Level.fromJson(Map<String, dynamic> json)
    : min = json['min'] as int,
      max = json['max'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['min'] = this.min;
    data['max'] = this.max;
    return data;
  }
}
