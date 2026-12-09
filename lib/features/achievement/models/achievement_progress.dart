class AchievementProgress {
  int id;
  List<int> bits;
  int? current;
  int? max;
  int repeated;
  bool done;
  bool? unlocked;
  int points = 0;
  int? maxPoints;

  AchievementProgress({
    required this.id,
    required this.done,
    this.bits = const [],
    this.current,
    this.max,
    this.repeated = 0,
    this.unlocked,
  });

  AchievementProgress.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      bits = json['bits'] == null ? [] : List<int>.from(json['bits'] as List),
      current = json['current'] as int?,
      max = json['max'] as int?,
      repeated = (json['repeated'] as int?) ?? 0,
      done = json['done'] as bool,
      unlocked = json['unlocked'] as bool?;

  Map<String, dynamic> toJson() => {
    'id': id,
    'bits': bits,
    'current': current,
    'max': max,
    'repeated': repeated,
    'done': done,
    'unlocked': unlocked,
  };
}
