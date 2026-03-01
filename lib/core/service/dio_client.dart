import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/utils/navigator_key.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late final Dio dio;
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  factory DioClient() {
    return _instance;
  }

  static DioClient get instance => _instance;

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        followRedirects: false,
        validateStatus: (status) {
          return status != null && status < 500;
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _logRequest(options);
          return handler.next(options);
        },
        onResponse: (response, handler) async {
          _logResponse(response);
          if (response.statusCode == 302) {
            await _forceLogout();
            return handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                type: DioExceptionType.badResponse,
                error: 'Session expired or unauthorized. Please log in again.',
              ),
            );
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          _logError(e);
          if (e.response?.statusCode == 302) {
            await _forceLogout();
          }
          return handler.next(e);
        },
      ),
    );
  }

  static const int _maxLogLength = 800;

  static void _logRequest(RequestOptions options) {
    if (!kDebugMode) return;
    final uri = options.uri.toString();
    final method = options.method;
    debugPrint('┌────────── API REQUEST ──────────');
    debugPrint('│ $method $uri');
    if (options.headers.isNotEmpty) {
      final headers = Map<String, dynamic>.from(options.headers);
      headers.removeWhere((k, v) => k.toLowerCase() == 'authorization' && v != null);
      debugPrint('│ Headers: $headers');
    }
    if (options.data != null) {
      final dataStr = options.data is Map || options.data is List
          ? jsonEncode(options.data)
          : options.data.toString();
      debugPrint('│ Body: ${dataStr.length > _maxLogLength ? '${dataStr.substring(0, _maxLogLength)}...' : dataStr}');
    }
    if (options.queryParameters.isNotEmpty) {
      debugPrint('│ Query: ${options.queryParameters}');
    }
    debugPrint('└──────────────────────────────────');
  }

  static void _logResponse(Response response) {
    if (!kDebugMode) return;
    final status = response.statusCode;
    final uri = response.requestOptions.uri.toString();
    debugPrint('┌────────── API RESPONSE ──────────');
    debugPrint('│ $uri');
    debugPrint('│ Status: $status');
    if (response.data != null) {
      String dataStr;
      if (response.data is Map || response.data is List) {
        dataStr = jsonEncode(response.data);
      } else {
        dataStr = response.data.toString();
      }
      debugPrint('│ Body: ${dataStr.length > _maxLogLength ? '${dataStr.substring(0, _maxLogLength)}...' : dataStr}');
    }
    debugPrint('└──────────────────────────────────');
  }

  static void _logError(DioException e) {
    if (!kDebugMode) return;
    debugPrint('┌────────── API ERROR ──────────');
    debugPrint('│ ${e.requestOptions.method} ${e.requestOptions.uri}');
    debugPrint('│ Type: ${e.type}');
    debugPrint('│ Message: ${e.message}');
    if (e.response != null) {
      debugPrint('│ Status: ${e.response!.statusCode}');
      if (e.response!.data != null) {
        final d = e.response!.data;
        final str = d is Map || d is List ? jsonEncode(d) : d.toString();
        debugPrint('│ Body: ${str.length > _maxLogLength ? '${str.substring(0, _maxLogLength)}...' : str}');
      }
    }
    debugPrint('└──────────────────────────────────');
  }

  Future<void> _forceLogout() async {
    await secureStorage.delete(key: 'auth_token');
    // Navigate to login screen and remove all previous routes
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  }
}
