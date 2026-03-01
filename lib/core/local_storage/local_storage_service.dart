import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tvk_poster/data/models/app_basic_details.dart';

class LocalStorageService {
  static const String _basicDetailsKey = "basic_details";
  static const String _paymentStatus = 'payment_status';

  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  /// Save Basic Details JSON to local storage
  static Future<void> saveBasicDetails(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(data); // Convert map → string
    await prefs.setString(_basicDetailsKey, jsonString);
  }

  /// Load Basic Details from local storage
  static Future<AppBasicDetails?> getBasicDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_basicDetailsKey);

    if (jsonString == null) return null;

    final jsonMap = jsonDecode(jsonString);
    return AppBasicDetails.fromJson(jsonMap);
  }

  /// Clear stored basic details
  static Future<void> clearBasicDetails() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_basicDetailsKey);
  }

  /// Save payment status securely
  Future<void> savePaymentStatus(String status) async {
    await secureStorage.write(key: _paymentStatus, value: status);
  }

  /// Read payment status securely
  Future<String?> getPaymentStatus() async {
    return await secureStorage.read(key: _paymentStatus);
  }

  Future<void> clearGeneratedFrames() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final framesDir = Directory('${directory.path}/generated_frames');

      if (await framesDir.exists()) {
        await framesDir.delete(recursive: true);
        debugPrint('Generated frames cleared successfully');
      }
    } catch (e) {
      debugPrint('Error clearing generated frames: $e');
    }
  }

}
