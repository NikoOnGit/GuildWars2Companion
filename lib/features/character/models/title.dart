class AccountTitle {
  int id;
  String name;
  int? achievement;
  List<int>? achievements;

  AccountTitle({
    required this.id,
    required this.name,
    this.achievement,
    this.achievements,
  });

  AccountTitle.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      name = json['name'] as String,
      achievement = json['achievement'] as int?,
      achievements = (json['achievements'] as List?)?.cast<int>();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['achievement'] = this.achievement;
    data['achievements'] = this.achievements;
    return data;
  }
}
