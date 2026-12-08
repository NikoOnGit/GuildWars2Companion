import 'package:guildwars2_companion/features/account/models/account.dart';

Account createTestAccount({
  String id = 'test-id',
  String name = 'Test account',
  int age = 10000,
  int dailyAp = 0,
  int monthlyAp = 0,
}) => Account(
  id: id,
  name: name,
  age: age,
  world: 1,
  guilds: const [],
  created: '2022-01-01T00:00:00Z',
  access: const [],
  commander: false,
  fractalLevel: 0,
  dailyAp: dailyAp,
  monthlyAp: monthlyAp,
  wvwRank: 0,
);
