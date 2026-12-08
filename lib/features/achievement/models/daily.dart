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

  DailyGroup.fromJson(Map<String, dynamic> json)
    : pve = _readDailies(json['pve']),
      pvp = _readDailies(json['pvp']),
      wvw = _readDailies(json['wvw']),
      fractals = _readDailies(json['fractals']),
      special = _readDailies(json['special']);

  static List<Daily> _readDailies(dynamic value) =>
      (value as List?)?.map((entry) => Daily.fromJson(entry)).toList() ?? [];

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

  Daily.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      level = json['level'] != null ? Level.fromJson(json['level']) : null,
      requiredAccess = (json['required_access'] as List).cast<String>();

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
