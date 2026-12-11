import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

Future<List<String>?> loadOptionalProgress(
  String name,
  Future<List<String>> Function() load,
  void Function()? onUnavailable,
) async {
  try {
    return await load();
  } on DioException catch (error) {
    if (onUnavailable == null ||
        error.type == DioExceptionType.cancel ||
        error.type == DioExceptionType.unknown) {
      rethrow;
    }
    debugPrint('$name progress unavailable: ${error.type.name}');
  } on TypeError catch (error) {
    if (onUnavailable == null) rethrow;
    debugPrint('$name progress response invalid: ${error.runtimeType}');
  } on FormatException catch (error) {
    if (onUnavailable == null) rethrow;
    debugPrint('$name progress response invalid: ${error.runtimeType}');
  }
  onUnavailable();
  return null;
}
