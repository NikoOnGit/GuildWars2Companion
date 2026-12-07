class TokenInfo {
  final String? id;
  final String? name;
  final List<String> permissions;

  TokenInfo({this.id, this.name, required this.permissions});

  factory TokenInfo.fromJson(Map<String, dynamic> json) => TokenInfo(
    id: json['id'] as String?,
    name: json['name'] as String?,
    permissions: List<String>.from(json['permissions'] as List),
  );

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'permissions': permissions};
  }
}
