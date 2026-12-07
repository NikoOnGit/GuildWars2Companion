class TokenEntry {
  int? id;
  final String name;
  final String date;
  final String token;

  TokenEntry({
    this.id,
    required this.name,
    required this.date,
    required this.token,
  });

  factory TokenEntry.fromDb(Map<String, dynamic> json) => TokenEntry(
    id: json['id'] as int?,
    name: json['name'] as String,
    date: json['date'] as String,
    token: json['token'] as String,
  );

  Map<String, dynamic> toDb() {
    return {'id': id, 'name': name, 'date': date, 'token': token};
  }
}
