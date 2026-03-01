import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/basic_details_bloc/basic_details_bloc.dart';
import 'package:tvk_poster/presentation/cubit/language_cubit/language_cubit.dart';
import 'package:tvk_poster/presentation/views/account/contact_us_screen.dart';
import 'package:tvk_poster/presentation/views/account/delete_account_screen.dart';
import 'package:tvk_poster/presentation/views/account/my_frame_screen.dart';
import 'package:tvk_poster/presentation/views/account/subscription_detail_screen.dart';
import 'package:tvk_poster/presentation/views/auth/login_screen.dart';
import 'package:tvk_poster/presentation/views/btm_nav_bar.dart';

class Lotus extends StatefulWidget {
  const Lotus({super.key});

  @override
  State<Lotus> createState() => _LotusState();
}

class _LotusState extends State<Lotus> {
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  bool _isInitReady = false;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (mounted) {
      context.read<BasicDetailsBloc>().add(
        PerformBasicDetailsEvent(localeCode: 'en'),
      );
    }
  }

  Future<void> _checkAuthStatus() async {
    String? token = await secureStorage.read(key: 'auth_token');
    if (mounted) {
      setState(() {
        _isAuthenticated = token != null;
        _isInitReady = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, Locale>(
      builder: (context, locale) {
        return MaterialApp(
          title: 'TVK Poster',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: 'Poppins-Regular',
            primaryColor: AppColorConstants.primaryColor,
          ),
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ta')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: BlocListener<BasicDetailsBloc, BasicDetailsState>(
            listener: (context, state) {
              if (state is BasicDetailsSuccess) {
                _checkAuthStatus();
              }
            },
            child: _isInitReady
                ? (_isAuthenticated
                ? const BtmNavBar()
                : const LoginScreen())
                : const SplashLoadingScreen(), // 🔥 FULL SCREEN IMAGE HERE
          ),
          routes: {
            '/myFrame': (context) => const MyFrameScreen(),
            '/deleteAccount': (context) => const DeleteAccountScreen(),
            '/contactUs': (context) => const ContactUsScreen(),
            '/login': (context) => const LoginScreen(),
            '/subscriptionDetail': (context) =>
            const SubscriptionDetailScreen(),
          },
        );
      },
    );
  }
}

class SplashLoadingScreen extends StatelessWidget {
  const SplashLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Background white
      body: Center(
        child: Image.asset(
          "assets/images/splash_logo.png",
          width: MediaQuery.of(context).size.width * 0.6, // 🔥 60% width
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}