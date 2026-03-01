import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/service/dio_client.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tvk_poster/core/constants/api_end_point_constants.dart';
import 'package:tvk_poster/data/models/account_model.dart';
import 'package:tvk_poster/data/models/my_frame_model.dart';
import 'package:tvk_poster/data/models/payment_info_model.dart';
import 'package:tvk_poster/data/models/subscription_model.dart';
import 'package:tvk_poster/data/models/payment_details_model.dart';

class AccountRepo {
  final Dio dio = DioClient.instance.dio;
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  Future<String> _getLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    final isTamil = prefs.getBool('isTamil') ?? false;
    return isTamil ? 'ta' : 'en';
  }

  Future getAccountData() async {
    String? authValue = await secureStorage.read(key: 'auth_token');

    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.accountApi,
        data: {'locale': localeCode},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            "contentType": "application/json",
          },
        ),
      );
      return AccountModel.fromJson(response.data);
    } catch (e) {
      print('Error in the api : $e');
    }
  }

  Future getSubscriptionData() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.subscriptionApi,
        data: {'locale': localeCode},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            'locale': localeCode,
            "contentType": "application/json",
          },
        ),
      );
      return SubscriptionResponse.fromJson(response.data);
    } catch (e) {
      print('Error in the api : $e');
    }
  }

  Future getMyFrameData() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    String? staticBearerToken = await secureStorage.read(
      key: 'static_auth_token',
    );

    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.myFrameApi,
        data: {'locale': localeCode},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue ?? staticBearerToken,
            "contentType": "application/json",
          },
        ),
      );
      return FrameResponseModel.fromJson(response.data);
    } catch (e) {
      print('Error in the api : $e');
    }
  }

  Future<void> uploadFramesBulk({
    // required List<Map<String, dynamic>> frames,
    required String fullName,
    required String title1,
    required String title2,
    required String title3,
  }) async {
    String? token = await secureStorage.read(key: 'auth_token');
    final localeCode = await _getLocaleCode();

    try {
      final formData = FormData();

      formData.fields.addAll([
        MapEntry("p1_full_name", fullName),
        MapEntry("p1_title1", title1),
        MapEntry("p1_title2", title2),
        MapEntry("p1_title3", title3),
      ]);

      // for (var frame in frames) {
      //   formData.files.add(
      //     MapEntry(
      //       "p1_frams[]",
      //       MultipartFile.fromBytes(
      //         frame["bytes"],
      //         filename: frame["filename"],
      //         contentType: MediaType('image', 'png'),
      //       ),
      //     ),
      //   );
      // }

      // print("🚀 Uploading ${frames.length} files");

      final response = await dio.post(
        ApiEndPointConstants.frameUploadApi,
        data: formData,
        options: Options(
          headers: {
            "Content-Type": "multipart/form-data",
            "poster_check": "HTRF35Poster90io@#Xcv100RF",
            "locale": localeCode,
            "Authorization": token,
          },
          followRedirects: false,
          validateStatus: (status) => status! < 500,
        ),
      );

      print("📩 Response: ${response.statusCode} → ${response.data}");
    } catch (e, s) {
      print("❌ Upload Error: $e\n$s");
    }
  }

  Future getOffilePaymentData() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.get(
        ApiEndPointConstants.offlinePaymnetApi,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            'locale': localeCode,

            "contentType": "application/json",
          },
        ),
      );
      return PaymentInfoResponse.fromJson(response.data);
    } catch (e) {
      print('Error in the api : $e');
    }
  }

  Future createOrder({required String subscriptionId}) async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.post(
        ApiEndPointConstants.orderCreateApi,
        data: {'p1_subscription_id': subscriptionId},
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            'locale': localeCode,
            "contentType": "application/json",
          },
        ),
      );
      return response.data;
    } catch (e) {
      print('Error in the api : $e');
      rethrow;
    }
  }

  Future editProfile({
    required String name,
    required String number,
    File? profilePic,
  }) async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    final localeCode = await _getLocaleCode();
    try {
      final formData = FormData.fromMap({
        'p1_full_name': name.trim(),
        'p1_mobile': number.trim(),
      });

      if (profilePic != null) {
        String fileName = profilePic.path.split('/').last;
        formData.files.add(
          MapEntry(
            'p1_photo',
            await MultipartFile.fromFile(profilePic.path, filename: fileName),
          ),
        );
      }

      Response response = await dio.post(
        ApiEndPointConstants.editProfile,
        data: formData,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            'locale': localeCode,
            "contentType": "multipart/form-data",
          },
        ),
      );
      return response.data;
    } catch (e) {
      print('Error in api: $e');
      throw e;
    }
  }

  Future getPaymentDetails() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    final localeCode = await _getLocaleCode();

    try {
      Response response = await dio.get(
        ApiEndPointConstants.paymentDetailsApi,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            'locale': localeCode,
            "contentType": "application/json",
          },
        ),
      );
      return PaymentDetailsResponse.fromJson(response.data);
    } catch (e) {
      print('Error in the api : $e');
    }
  }

  Future deleteAccount() async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    try {
      final Response response = await dio.post(
        ApiEndPointConstants.deleteAccount,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            "contentType": "application/json",
          },
        ),
      );
      if (response.statusCode == 200) {
        final data = response.data;
        return data['message'];
      }
    } catch (e) {
      print('Error in the api : $e');
      return 'Somethink went wrong';
    }
  }

  Future uploadPaymentReceipt({required File receiptFile}) async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    final localeCode = await _getLocaleCode();

    try {
      String fileName = receiptFile.path.split('/').last;

      final formData = FormData.fromMap({
        'payment_photo': await MultipartFile.fromFile(
          receiptFile.path,
          filename: fileName,
        ),
        'subscription_id': '2',
        'payment_type': 'offline',
      });

      Response response = await dio.post(
        ApiEndPointConstants.confirmPaymentApi,
        data: formData,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            'locale': localeCode,
            "contentType": "multipart/form-data",
          },
        ),
      );
      return response.data;
    } catch (e) {
      print('Error in uploadPaymentReceipt : $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createOrderHtml({
    required String subscriptionId,
    required String amount,
  }) async {
    String? authValue = await secureStorage.read(key: 'auth_token');

    final response = await dio.post(
      'https://lotusposter.in/api/p1-payu-create-order',
      data: {
        'p1_subscription_id': subscriptionId,
        'p1_amount': amount,
        'locale': 'en',
      },
      options: Options(
        headers: {
          'poster_check': 'HTRF35Poster90io@#Xcv100RF',
          'locale': 'en',
          'Authorization': authValue,
        },
      ),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to create PayU order");
    }

    final payuUrl = response.data['url'];
    final payuData = Map<String, dynamic>.from(response.data['data']);
    final txnid = payuData['txnid']?.toString();

    // 🔥 CONVERT JSON → HTML HERE
    final html = buildPayUHtml(url: payuUrl, data: payuData);

    return {'html': html, 'txnid': txnid};
  }

  String buildPayUHtml({
    required String url,
    required Map<String, dynamic> data,
  }) {
    final buffer = StringBuffer();

    data.forEach((key, value) {
      buffer.writeln("<input type='hidden' name='$key' value='$value' />");
    });

    return """
<!DOCTYPE html>
<html>
  <head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
  </head>
  <body onload="document.forms[0].submit()">
    <form method="POST" action="$url">
      ${buffer.toString()}
    </form>
  </body>
</html>
""";
  }

  Future<Uint8List?> removeBackground(File imageFile) async {
    String? authValue = await secureStorage.read(key: 'auth_token');
    final localeCode = await _getLocaleCode();

    try {
      String fileName = imageFile.path.split('/').last;

      final formData = FormData.fromMap({
        'photo': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      // print("🚀 Removing background for ${imageFile.path}");

      final response = await dio.post(
        ApiEndPointConstants.removeBg,
        data: formData,
        options: Options(
          headers: {
            'poster_check': 'HTRF35Poster90io@#Xcv100RF',
            'Authorization': authValue,
            'locale': localeCode,
            "contentType": "multipart/form-data",
          },
          responseType: ResponseType.json, // Expecting JSON
        ),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Data: ${response.data}');

      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> data = response.data is Map
            ? response.data
            : jsonDecode(response.data.toString());

        if (data['image_url'] != null) {
          String imageUrl = data['image_url'];
          // Construct full URL using the domain, not the API base URL
          // Base domain is https://lotusposter.in
          String fullUrl = 'https://lotusposter.in$imageUrl';

          print('Downloading removed background image from: $fullUrl');

          // Download the image bytes
          final imageResponse = await dio.get<List<int>>(
            fullUrl,
            options: Options(responseType: ResponseType.bytes),
          );

          if (imageResponse.statusCode == 200 && imageResponse.data != null) {
            return Uint8List.fromList(imageResponse.data!);
          } else {
            print(
              'Failed to download image. Status: ${imageResponse.statusCode}',
            );
            return null;
          }
        } else {
          print('image_url not found in response');
          return null;
        }
      }
    } catch (e) {
      print('Error calling remove-bg API: $e');
      return null;
    }
    return null;
  }
}
