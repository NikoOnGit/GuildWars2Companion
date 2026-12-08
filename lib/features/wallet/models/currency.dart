class Currency {
  int id;
  String name;
  String description;
  int order;
  String icon;
  int? value;
  final bool metadataAvailable;

  Currency({
    required this.id,
    required this.name,
    required this.description,
    required this.order,
    required this.icon,
    this.value,
    this.metadataAvailable = true,
  });

  Currency.withoutMetadata({required this.id, required this.value})
    : name = '',
      description = '',
      order = 0,
      icon = '',
      metadataAvailable = false;

  Currency.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      name = json['name'] as String,
      description = json['description'] as String,
      order = json['order'] as int,
      icon = json['icon'] as String,
      metadataAvailable = true;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    data['order'] = this.order;
    data['icon'] = this.icon;
    return data;
  }
}
