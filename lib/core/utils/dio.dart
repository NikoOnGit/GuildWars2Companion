import 'package:dio/dio.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:meta/meta.dart';

class DioUtil {
  final TokenService tokenService;
  final ConfigurationService configurationService;

  DioUtil({
    @required this.tokenService,
    @required this.configurationService
  });

  Dio getDioInstance({
    bool includeTokenInterceptor = true
  }) {
    Dio dio = Dio(
      BaseOptions(
        baseUrl: Urls.baseUrl,
        followRedirects: false,
        validateStatus: (status) => status < 500,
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
            options.headers.addAll({
              'Authorization': 'Bearer ${await tokenService.getToken()}',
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