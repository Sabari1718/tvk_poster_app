import 'package:dio/dio.dart';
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
        onResponse: (response, handler) async {
          if (response.statusCode == 302) {
            await _forceLogout();
            // Reject the request so the caller knows something went wrong,
            // or just resolve with the response but UI will have changed.
            // Best to probably let it flow or reject.
            // If we assume 302 is purely for logout, we can reject.
            // But to be safe, let's handler.next(response) but navigation happens.
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 302) {
            await _forceLogout();
          }
          return handler.next(e);
        },
      ),
    );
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
