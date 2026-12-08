import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class ApiFixture implements HttpClientAdapter {
  final Map<String, Object?> responses;
  final statusCodes = <String, int>{};
  final requests = <RequestOptions>[];
  final Dio dio;

  ApiFixture(this.responses)
    : dio = Dio(
        BaseOptions(
          baseUrl: 'https://example.invalid/v2',
          validateStatus: (status) => status != null && status < 500,
        ),
      ) {
    dio.httpClientAdapter = this;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (!responses.containsKey(options.path)) {
      throw StateError('Unexpected fixture request: ${options.path}');
    }
    return ResponseBody.fromString(
      jsonEncode(responses[options.path]),
      statusCodes[options.path] ?? 200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
