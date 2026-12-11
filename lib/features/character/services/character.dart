import 'package:dio/dio.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/profession.dart';
import 'package:guildwars2_companion/features/character/models/title.dart';

class CharacterService {
  List<AccountTitle>? _titles;

  Dio dio;

  CharacterService({required this.dio});

  Future<List<Character>> getCharacters() async {
    final response = await dio.get(
      Urls.charactersUrl,
      options: Options(headers: {'X-Schema-Version': '2020-07-01T00:00:00Z'}),
    );

    if (response.statusCode == 200) {
      List characters = response.data;
      return characters.map((a) => Character.fromJson(a)).toList();
    }

    throw Exception();
  }

  Future<List<AccountTitle>> getTitles({bool forceRefresh = false}) async {
    final titles = _titles;
    if (!forceRefresh && titles != null) {
      return titles;
    }

    final response = await dio.get(Urls.titlesUrl);

    if (response.statusCode == 200) {
      List titles = response.data;
      _titles = titles.map((a) => AccountTitle.fromJson(a)).toList();
      return _titles!;
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<Profession>> getProfessions() async {
    final response = await dio.get(Urls.professionsUrl);

    if (response.statusCode == 200) {
      List professions = response.data;
      return professions.map((a) => Profession.fromJson(a)).toList();
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }
}
