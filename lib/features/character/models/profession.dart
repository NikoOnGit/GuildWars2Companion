class Profession {
  String id;
  String name;
  String? icon;
  String? iconBig;

  Profession({required this.id, required this.name, this.icon, this.iconBig});

  Profession.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      icon = json['icon'] as String?,
      iconBig = json['icon_big'] as String?;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'icon_big': iconBig,
  };
}
