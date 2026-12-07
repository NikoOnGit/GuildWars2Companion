class Mini {
  int id;
  String name;
  String? icon;
  int? order;
  int? itemId;

  Mini({
    required this.id,
    required this.name,
    this.icon,
    this.order,
    this.itemId,
  });

  Mini.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      name = json['name'] as String,
      icon = json['icon'] as String?,
      order = json['order'] as int?,
      itemId = json['item_id'] as int?;

  Mini.fromDb(Map<String, dynamic> json)
    : id = json['id'] as int,
      name = json['name'] as String,
      icon = json['icon'] as String?,
      order = json['display_order'] as int?,
      itemId = json['itemId'] as int?;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['icon'] = this.icon;
    data['order'] = this.order;
    data['item_id'] = this.itemId;
    return data;
  }

  Map<String, dynamic> toDb() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['icon'] = this.icon;
    data['display_order'] = this.order;
    data['itemId'] = this.itemId;
    return data;
  }
}
