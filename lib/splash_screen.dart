import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/presentation/blocs/basic_details_bloc/basic_details_bloc.dart';
import 'package:tvk_poster/presentation/views/auth/login_screen.dart';
import 'package:tvk_poster/presentation/views/btm_nav_bar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  final FlutterSecureStorage secureStorage =
  const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  /// ✅ SAFE INITIALIZATION (DEBUG + APK WORK)
  Future<void> _initializeApp() async {

    /// Load basic API details
    context.read<BasicDetailsBloc>().add(
      PerformBasicDetailsEvent(localeCode: 'en'),
    );

    /// Splash delay
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    /// Check login token
    String? token =
    await secureStorage.read(key: 'auth_token');

    bool isLoggedIn = token != null;

    /// Navigate safely
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) =>
        isLoggedIn
            ? const BtmNavBar()
            : const LoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      /// ✅ BIG CENTER SPLASH IMAGE
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: Image.asset(
            "assets/images/splash_logo.png",
            width: MediaQuery.of(context).size.width * 0.9,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}