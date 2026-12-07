class Account {
  final String id;
  final String name;
  final int age;
  final int world;
  final List<String> guilds;
  final List<String>? guildLeader;
  final String created;
  final List<String> access;
  final bool commander;
  final int fractalLevel;
  final int dailyAp;
  final int monthlyAp;
  final int wvwRank;

  Account({
    required this.id,
    required this.name,
    required this.age,
    required this.world,
    required this.guilds,
    this.guildLeader,
    required this.created,
    required this.access,
    required this.commander,
    required this.fractalLevel,
    required this.dailyAp,
    required this.monthlyAp,
    required this.wvwRank,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: json['id'] as String,
    name: json['name'] as String,
    age: json['age'] as int,
    world: json['world'] as int,
    guilds: List<String>.from(json['guilds'] as List),
    guildLeader: json['guild_leader'] == null
        ? null
        : List<String>.from(json['guild_leader'] as List),
    created: json['created'] as String,
    access: List<String>.from(json['access'] as List),
    commander: json['commander'] as bool,
    fractalLevel: json['fractal_level'] as int,
    dailyAp: json['daily_ap'] as int,
    monthlyAp: json['monthly_ap'] as int,
    wvwRank: json['wvw_rank'] as int,
  );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'world': world,
      'guilds': guilds,
      'guild_leader': guildLeader,
      'created': created,
      'access': access,
      'commander': commander,
      'fractal_level': fractalLevel,
      'daily_ap': dailyAp,
      'monthly_ap': monthlyAp,
      'wvw_rank': wvwRank,
    };
  }
}
