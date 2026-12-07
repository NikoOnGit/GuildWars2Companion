class Crafting {
  String discipline;
  int rating;
  bool active;

  Crafting({
    required this.discipline,
    required this.rating,
    required this.active,
  });

  Crafting.fromJson(Map<String, dynamic> json)
    : discipline = json['discipline'] as String,
      rating = json['rating'] as int,
      active = json['active'] as bool;

  Map<String, dynamic> toJson() => {
    'discipline': discipline,
    'rating': rating,
    'active': active,
  };
}
