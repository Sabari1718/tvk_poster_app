import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:tvk_poster/data/repositories/home_repo.dart';
import 'package:tvk_poster/splash_screen.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';

import 'package:tvk_poster/presentation/views/account/contact_us_screen.dart';
import 'package:tvk_poster/presentation/views/account/delete_account_screen.dart';
import 'package:tvk_poster/presentation/views/account/my_frame_screen.dart';
import 'package:tvk_poster/presentation/views/account/subscription_detail_screen.dart';
import 'package:tvk_poster/presentation/views/account/subscription_screen.dart';
import 'package:tvk_poster/presentation/views/auth/login_screen.dart';

import 'package:tvk_poster/presentation/blocs/basic_details_bloc/basic_details_bloc.dart';
import 'package:tvk_poster/presentation/blocs/explore_bloc/explore_bloc.dart';
import 'package:tvk_poster/presentation/blocs/categories_poster_bloc/categories_posters_bloc.dart';
import 'package:tvk_poster/presentation/blocs/create_post_oc/create_post_bloc.dart';
import 'package:tvk_poster/presentation/blocs/delete_account_bloc/delete_account_bloc.dart';
import 'package:tvk_poster/presentation/blocs/download_poster_bloc/download_poster_bloc.dart';
import 'package:tvk_poster/presentation/blocs/forget_password_bloc/forget_password_bloc.dart';
import 'package:tvk_poster/presentation/blocs/home_bloc/home_bloc.dart';
import 'package:tvk_poster/presentation/blocs/login_bloc/login_bloc.dart';
import 'package:tvk_poster/presentation/blocs/my_account_bloc/my_account_bloc.dart';
import 'package:tvk_poster/presentation/blocs/my_frame_bloc/my_frame_bloc.dart';
import 'package:tvk_poster/presentation/blocs/offline_payment/offline_payment_bloc.dart';
import 'package:tvk_poster/presentation/blocs/product_post_bloc/product_post_bloc.dart';
import 'package:tvk_poster/presentation/blocs/registration_bloc/registration_bloc.dart';
import 'package:tvk_poster/presentation/blocs/subscription_bloc/subscription_bloc.dart';
import 'package:tvk_poster/presentation/blocs/trends_bloc/trends_bloc.dart';
import 'package:tvk_poster/presentation/blocs/user_frame_bloc/user_frame_bloc.dart';
import 'package:tvk_poster/presentation/blocs/view_all_bloc/view_all_bloc.dart';

import 'package:tvk_poster/presentation/cubit/bottom_nav_cubit/bottom_nav_cubit.dart';
import 'package:tvk_poster/presentation/cubit/business_photo_view_cubit/business_photo_viewer_cubit.dart';
import 'package:tvk_poster/presentation/cubit/create_post_preview_cubit/create_post_preview_cubit.dart';
import 'package:tvk_poster/presentation/cubit/frame_check_cubit/frame_check_cubit.dart';
import 'package:tvk_poster/presentation/cubit/home_cubit/chips_cubit.dart';
import 'package:tvk_poster/presentation/cubit/language_cubit/language_cubit.dart';
import 'package:tvk_poster/presentation/cubit/poster_editor/poster_editor_cubit.dart';

/// ✅ NETWORK FIX FOR RELEASE APK
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  /// 🔥 IMPORTANT FIX
  HttpOverrides.global = MyHttpOverrides();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LoginBloc()),
        BlocProvider(create: (_) => HomeBloc()),
        BlocProvider(create: (_) => ChipsCubit()),
        BlocProvider(create: (_) => CreatePostPreviewCubit()),
        BlocProvider(create: (_) => PosterEditorCubit()),
        BlocProvider(create: (_) => CreatePostBloc()),
        BlocProvider(create: (_) => UserFrameBloc()),
        BlocProvider(create: (_) => FrameCheckCubit()),
        BlocProvider(create: (_) => ProductPostBloc()),
        BlocProvider(create: (_) => DownloadPosterBloc()),
        BlocProvider(create: (_) => BottomNavCubit()),
        BlocProvider(
          create: (_) =>
          MyAccountBloc()
            ..add(PerformMyAccountEvent(isFrameGenerate: false)),
        ),
        BlocProvider(create: (_) => ExploreBloc()),
        BlocProvider(create: (_) => BusinessPhotoViewerCubit()),
        BlocProvider(create: (_) => SubscriptionBloc()),
        BlocProvider(create: (_) => TrendsBloc()),
        BlocProvider(create: (_) => MyFrameBloc()),
        BlocProvider(create: (_) => CategoriesPostersBloc()),
        BlocProvider(create: (_) => DeleteAccountBloc()),
        BlocProvider(create: (_) => ForgetPasswordBloc()),
        BlocProvider(create: (_) => OfflinePaymentBloc()),
        BlocProvider(create: (_) => ViewAllBloc(HomeRepo())),
        BlocProvider(create: (_) => LanguageCubit()),
        BlocProvider(
          create: (_) =>
          BasicDetailsBloc()
            ..add(PerformBasicDetailsEvent(localeCode: 'ta')),
        ),
        BlocProvider(create: (_) => RegistrationBloc()),
      ],
      child: const AppRoot(),
    ),
  );
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, Locale>(
      builder: (context, locale) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'TVK Poster',
          theme: ThemeData(
            fontFamily: 'Poppins-Regular',
            primaryColor: AppColorConstants.primaryColor,
          ),
          locale: locale,
          supportedLocales: const [
            Locale('en'),
            Locale('ta'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const SplashScreen(),
          routes: {
            '/subscription': (_) => const SubscriptionScreen(),
            '/subscriptionDetail': (_) =>
            const SubscriptionDetailScreen(),
            '/editFrame': (_) => const MyFrameScreen(),
            '/myFrame': (_) => const MyFrameScreen(),
            '/deleteAccount': (_) => const DeleteAccountScreen(),
            '/contactUs': (_) => const ContactUsScreen(),
            '/login': (_) => const LoginScreen(),
          },
        );
      },
    );
  }
}