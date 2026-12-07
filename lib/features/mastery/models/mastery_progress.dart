class MasteryProgress {
  int id;
  int level;

  MasteryProgress({required this.id, required this.level});

  MasteryProgress.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      level = json['level'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['level'] = this.level;
    return data;
  }
}
