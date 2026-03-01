import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/service/dio_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tvk_poster/core/constants/api_end_point_constants.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/data/models/feed_poster_response_model.dart';

class ExploreRepo {
  final Dio dio = DioClient.instance.dio;
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();
  Future<String> _getLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    final isTamil = prefs.getBool('isTamil') ?? false;
    return isTamil ? 'ta' : 'en';
  }

  Future getExploreData() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    String? staticBearerToken = await secureStorage.read(
      key: 'static_auth_token',
    );
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.businessApi,
        data: {'locale': localeCode},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue ?? staticBearerToken,
            'locale': localeCode,
            "contentType": "application/json",
          },
        ),
      );
      return FeedPosterResponseModel.fromJson(response.data);
    } catch (e) {
      print('Error in the api : $e');
    }
  }
}
