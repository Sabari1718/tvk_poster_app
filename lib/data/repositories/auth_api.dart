import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/constants/api_end_point_constants.dart';
import 'package:tvk_poster/core/local_storage/local_storage_service.dart';
import 'package:tvk_poster/core/service/dio_client.dart';
import 'package:tvk_poster/data/models/app_basic_details.dart';
import 'package:tvk_poster/data/models/register_model.dart';

class AuthApi {
  final Dio dio = DioClient.instance.dio;
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  /// ✅ Real login API – uses Bearer token from response for all APIs
  Future authenticate(String number, String password) async {
    try {
      final Response response = await dio.post(
        ApiEndPointConstants.login,
        data: {
          'p1_mobile': number.trim(),
          'p1_password': password,
        },
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Content-Type': 'application/json',
          },
        ),
      );

      final body = response.data;
      if (body == null) {
        return {"status": 0, "message": "Invalid response"};
      }

      if (body['status'] == 0) {
        return {
          "status": 0,
          "message": body['message'] ?? "Login failed",
        };
      }

      String? accessToken;
      if (body['accesstoken'] != null) {
        accessToken = body['accesstoken'].toString();
      } else if (body['response'] is Map && body['response']['accesstoken'] != null) {
        accessToken = body['response']['accesstoken'].toString();
      }

      if (accessToken == null || accessToken.isEmpty) {
        return {"status": 0, "message": "No token in response"};
      }

      final bearerToken = accessToken.startsWith('Bearer ') ? accessToken : 'Bearer $accessToken';
      await secureStorage.write(key: 'auth_token', value: bearerToken);
      await secureStorage.write(key: 'static_auth_token', value: bearerToken);

      return {
        "status": 1,
        "message": body['message'] ?? "Login Success",
      };
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['message'] ?? e.message ?? 'Login failed')
          : (e.message ?? 'Login failed');
      return {"status": 0, "message": msg.toString()};
    } catch (e) {
      print('Error in AuthApi: $e');
      return {"status": 0, "message": e.toString()};
    }
  }

  /// ✅ BASIC DETAILS API
  Future<AppBasicDetails?> getBasicDetailsData(String localeCode) async {
    try {
      final response = await dio.get(
        ApiEndPointConstants.basicDetailsApi,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'locale': localeCode,
          },
        ),
      );

      final data = AppBasicDetails.fromJson(response.data);

      /// store working authorization token
      await secureStorage.write(
        key: 'static_auth_token',
        value: 'Bearer ${data.response.authorization}',
      );

      await LocalStorageService.saveBasicDetails(response.data);

      return data;
    } catch (e) {
      print('Error in basic details api : $e');
      final cachedData = await LocalStorageService.getBasicDetails();
      return cachedData;
    }
  }

  /// ✅ REGISTER NORMAL WORKING
  Future registeration(RegistrationModel model) async {
    try {
      Response response = await dio.post(
        ApiEndPointConstants.register,
        data: model.toJson(),
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Content-Type': 'application/json',
          },
        ),
      );

      final body = response.data;

      if (body['status'] == 0) {
        return {
          "status": 0,
          "message": body['message'] ?? "Something went wrong",
        };
      }

      if (body['status'] == 1) {
        final userData = body['response'] as Map<String, dynamic>?;
        final rawToken = userData?['accesstoken']?.toString();
        if (rawToken != null && rawToken.isNotEmpty) {
          final bearerToken = rawToken.startsWith('Bearer ') ? rawToken : 'Bearer $rawToken';
          await secureStorage.write(key: 'auth_token', value: bearerToken);
          await secureStorage.write(key: 'static_auth_token', value: bearerToken);
        }

        return {
          "status": 1,
          "message": body['message'] ?? "Successfully Registered",
        };
      }

      return {"status": 0, "message": "Unexpected response"};
    } catch (e) {
      print("Register Error: $e");
      return {"status": 0, "message": e.toString()};
    }
  }

  /// ✅ FORGET PASSWORD NORMAL WORKING
  Future<Map<String, dynamic>?> forgetPassword({
    required String mobileNo,
    required String newPassword,
  }) async {
    try {
      final Response response = await dio.post(
        ApiEndPointConstants.forgetPasswordApi,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            "content-Type": "application/json",
          },
        ),
        data: {
          'p1_mobile': mobileNo,
          'p1_new_password': newPassword,
          'p1_confirm_password': newPassword,
        },
      );

      final body = response.data;

      if (body != null && body['status'] == 1) {
        return {
          "status": 1,
          "message": "Password updated successfully"
        };
      } else {
        return {
          "status": 0,
          "message": body?['message'] ?? 'Error occurred',
        };
      }
    } catch (e) {
      print('Forget password error: $e');
      return null;
    }
  }
}