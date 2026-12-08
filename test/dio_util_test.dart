import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/utils/dio.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';

class TestTokenService extends TokenService {
  int calls = 0;
  Object? error;
  String? token = 'test-token';

  @override
  Future<String?> getToken() async {
    calls++;
    final failure = error;
    if (failure != null) throw failure;
    return token;
  }
}

class TestHttpAdapter implements HttpClientAdapter {
  int statusCode = 200;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      '{"text":"example"}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late TestTokenService tokenService;
  late ConfigurationService configuration;
  late TestHttpAdapter adapter;
  late Dio dio;

  setUp(() {
    tokenService = TestTokenService();
    configuration = ConfigurationService();
    adapter = TestHttpAdapter();
  });

  tearDown(() {
    dio.close();
  });

  Dio createDio({bool includeToken = true}) {
    dio = DioUtil(
      tokenService: tokenService,
      configurationService: configuration,
    ).getDioInstance(includeTokenInterceptor: includeToken);
    dio.httpClientAdapter = adapter;
    return dio;
  }

  test('sends configured language and account token', () async {
    configuration.language = 'de';
    await createDio().get('/account');

    expect(adapter.lastRequest!.uri.toString(), '${Urls.baseUrl}/account');
    expect(adapter.lastRequest!.headers['Accept-Language'], 'de');
    expect(adapter.lastRequest!.headers['Authorization'], 'Bearer test-token');
    expect(tokenService.calls, 1);
    expect(dio.options.connectTimeout, const Duration(milliseconds: 7500));
    expect(dio.options.followRedirects, isFalse);
  });

  test('leaves token and default language headers out when disabled', () async {
    await createDio(includeToken: false).get(
      '/tokeninfo',
      options: Options(headers: {'Authorization': 'Bearer explicit-token'}),
    );

    expect(
      adapter.lastRequest!.headers.containsKey('Accept-Language'),
      isFalse,
    );
    expect(
      adapter.lastRequest!.headers['Authorization'],
      'Bearer explicit-token',
    );
    expect(tokenService.calls, 0);
  });

  for (final token in [null, '']) {
    test(
      'rejects missing selected token ($token) before network dispatch',
      () async {
        tokenService.token = token;
        await expectLater(
          createDio().get('/account'),
          throwsA(isA<DioException>()),
        );
        expect(adapter.lastRequest, isNull);
      },
    );
  }

  test('returns client errors and rejects server errors', () async {
    createDio(includeToken: false);
    adapter.statusCode = 404;
    final response = await dio.get('/example');
    expect(response.statusCode, 404);
    expect(response.data['text'], 'example');

    adapter.statusCode = 500;
    await expectLater(
      dio.get('/example'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status',
          500,
        ),
      ),
    );
  });

  test(
    'propagates token retrieval failures without sending a request',
    () async {
      final failure = StateError('token unavailable');
      tokenService.error = failure;

      await expectLater(
        createDio().get('/account').timeout(const Duration(seconds: 2)),
        throwsA(
          isA<DioException>().having(
            (error) => error.error,
            'cause',
            same(failure),
          ),
        ),
      );
      expect(adapter.lastRequest, isNull);
    },
  );
}
