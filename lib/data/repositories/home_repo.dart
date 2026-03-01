import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/service/dio_client.dart';
import 'package:tvk_poster/data/models/today_poster_response.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tvk_poster/core/constants/api_end_point_constants.dart';
import 'package:tvk_poster/core/local_storage/local_storage_service.dart';
import 'package:tvk_poster/data/models/category_poster_response_model.dart';
import 'package:tvk_poster/data/models/frame_model.dart';
import 'package:tvk_poster/data/models/home_model.dart';

class HomeRepo {
  final Dio dio = DioClient.instance.dio;
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  // 🔹 Get locale code
  Future<String> _getLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    final isTamil = prefs.getBool('isTamil') ?? false;
    return isTamil ? 'ta' : 'en';
  }

  // ---------------- HOME DATA ----------------

  Future getHomeData() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    String? staticBearerToken =
    await secureStorage.read(key: 'static_auth_token');
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.dashboardApi,
        data: {'locale': localeCode},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue ?? staticBearerToken,
            'Content-Type': 'application/json',
          },
        ),
      );

      final rawData = response.data;
      final Map<String, dynamic> json;
      if (rawData is List && rawData.isNotEmpty) {
        final first = rawData.first;
        json = first is Map
            ? Map<String, dynamic>.from(first)
            : <String, dynamic>{};
      } else if (rawData is Map) {
        json = Map<String, dynamic>.from(rawData);
      } else {
        json = <String, dynamic>{};
      }

      final apiResponse = json['response'];
      if (apiResponse is Map && apiResponse['profile_info'] != null) {
        await LocalStorageService().savePaymentStatus(
          apiResponse['profile_info']['payment_status']?.toString() ?? '0',
        );
      }

      return HomeResponseModel.fromJson(json);
    } catch (e) {
      print('Error in getHomeData API: $e');
      rethrow;
    }
  }

  // ---------------- FRAME DATA ----------------

  Future<List<FrameModel>> getFrameData() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    String? staticBearerToken =
    await secureStorage.read(key: 'static_auth_token');
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.frameApi,
        data: {'locale': localeCode},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue ?? staticBearerToken,
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data['response'];
      final requestData = data['request_data'] as List<dynamic>?;

      if (requestData == null || requestData.isEmpty) {
        return [];
      }

      return requestData
          .map((item) => FrameModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error in getFrameData API: $e');
      return [];
    }
  }

  // ---------------- CATEGORY POSTER ----------------

  Future getCategoriesPoster({
    required String categoryId,
    required String pageNum,
  }) async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    String? staticBearerToken =
    await secureStorage.read(key: 'static_auth_token');
    final localeCode = await _getLocaleCode();

    try {
      var data = FormData.fromMap({
        'locale': localeCode,
        'p1_category_id': categoryId,
      });

      Response response = await dio.post(
        '${ApiEndPointConstants.categoryPosterApi}?page=$pageNum',
        data: data,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue ?? staticBearerToken,
            'Content-Type': 'application/json',
          },
        ),
      );

      return CategoryPosterResponseModel.fromJson(response.data);
    } catch (e) {
      print('Error : $e');
    }
  }

  // ---------------- TODAY POSTERS ----------------

  Future<TodayPosterResponse> getTodayPosters() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    String? staticBearerToken =
    await secureStorage.read(key: 'static_auth_token');
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.todayPoster,
        data: {'locale': localeCode},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue ?? staticBearerToken,
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data['response'];

      if (data == null) {
        return TodayPosterResponse(
          todayPosters: [],
          feedPosters: [],
          hashtagArr: {},
        );
      }

      return TodayPosterResponse.fromJson(data);
    } catch (e) {
      print('Error in getTodayPosters API: $e');
      return TodayPosterResponse(
        todayPosters: [],
        feedPosters: [],
        hashtagArr: {},
      );
    }
  }

  // ---------------- FEED POSTERS ----------------

  Future<TodayPosterResponse> getFeedPosters() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    String? staticBearerToken =
    await secureStorage.read(key: 'static_auth_token');
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.businessApi,
        data: {'locale': localeCode},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue ?? staticBearerToken,
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data['response'];

      if (data == null) {
        return TodayPosterResponse(
          todayPosters: [],
          feedPosters: [],
          hashtagArr: {},
        );
      }

      return TodayPosterResponse.fromJson(data);
    } catch (e) {
      print('Error in getFeedPosters API: $e');
      return TodayPosterResponse(
        todayPosters: [],
        feedPosters: [],
        hashtagArr: {},
      );
    }
  }
}