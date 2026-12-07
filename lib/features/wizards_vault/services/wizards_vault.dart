import 'package:dio/dio.dart';
import 'package:guildwars2_companion/features/wizards_vault/models/objectives.dart';

class WizardsVaultService {
  final Dio dio;

  WizardsVaultService({required this.dio});

  Future<WizardsVaultObjectives> getObjectives(
    WizardsVaultPeriod period,
  ) async {
    final response = await dio.get('/account/wizardsvault/${period.name}');
    if (response.statusCode != 200) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 0,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    return WizardsVaultObjectives.fromJson(response.data, period);
  }
}
