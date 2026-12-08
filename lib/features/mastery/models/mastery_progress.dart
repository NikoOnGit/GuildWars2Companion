class MasteryProgress {
  int id;
  int? level;

  MasteryProgress({required this.id, this.level});

  MasteryProgress.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      level = json['level'] as int?;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    if (level != null) data['level'] = level;
    return data;
  }
}
