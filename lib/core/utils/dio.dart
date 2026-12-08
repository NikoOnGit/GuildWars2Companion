// @dart=2.12

import 'package:dio/dio.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';

class DioUtil {
  final TokenService tokenService;
  final ConfigurationService configurationService;

  DioUtil({
    required this.tokenService,
    required this.configurationService
  });

  Dio getDioInstance({
    bool includeTokenInterceptor = true
  }) {
    Dio dio = Dio(
      BaseOptions(
        baseUrl: Urls.baseUrl,
        followRedirects: false,
        validateStatus: (status) => status != null && status < 500,
        connectTimeout: Duration(milliseconds: 7500),
      ),
    );

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        if (configurationService.language != 'en') {
          options.headers.addAll({'Accept-Language': configurationService.language});
        }

        handler.next(options);
      }
    ));

    if (includeTokenInterceptor) {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) async {
          try {
            final token = await tokenService.getToken();
            if (token == null || token.isEmpty) {
              throw StateError('No account API key selected');
            }
            options.headers.addAll({
              'Authorization': 'Bearer $token',
            });
            handler.next(options);
          } catch (error, stackTrace) {
            handler.reject(DioException(
              requestOptions: options,
              error: error,
              stackTrace: stackTrace,
            ));
          }
        }
      ));
    }

    return dio;
  }
}
