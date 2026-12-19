import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';
import '../errors/exceptions.dart';
import 'demo_interceptor.dart';

/// Dio wrapper: injects the device token and maps errors to typed exceptions.
class DioClient {
  DioClient(this._prefs, {Dio? dio}) {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: ApiConstants.networkTimeout,
            receiveTimeout: ApiConstants.networkTimeout,
            sendTimeout: ApiConstants.networkTimeout,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _prefs.getString(ApiConstants.prefDeviceToken);
          if (token != null && token.isNotEmpty) {
            options.headers[ApiConstants.deviceAuthHeader] = token;
          }
          handler.next(options);
        },
      ),
    );

    if (DemoInterceptor.enabled) _dio.interceptors.add(DemoInterceptor());

    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(requestBody: true, compact: true, maxWidth: 100),
      );
    }
  }

  final SharedPreferences _prefs;
  late final Dio _dio;

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? query}) =>
      _execute(() => _dio.get<T>(path, queryParameters: query));

  Future<Response<T>> post<T>(String path, {Object? data}) =>
      _execute(() => _dio.post<T>(path, data: data));

  Future<Response<T>> _execute<T>(Future<Response<T>> Function() fn) async {
    try {
      return await fn();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Exception _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(e.message ?? 'Connection error');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        final message = _message(e.response?.data) ?? 'Request failed';
        if (status == 401) return UnauthorizedException(message);
        if (status == 404) return NotFoundException(message);
        return ServerException(message: message, statusCode: status);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ServerException(message: e.message ?? 'Unknown error');
    }
  }

  String? _message(Object? body) {
    if (body is Map) {
      final err = body['error'];
      if (err is Map && err['message'] is String) {
        return err['message'] as String;
      }
      if (body['message'] is String) return body['message'] as String;
      if (body['title'] is String) return body['title'] as String;
    }
    return null;
  }
}
