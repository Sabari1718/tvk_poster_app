import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';

class AppIconDataConstants {
  static const IconData phone = Icons.phone;
  static const IconData lock = Icons.lock;
  static final Widget home = SvgPicture.asset('assets/icons/home.svg');
  static final Widget trends = SvgPicture.asset('assets/icons/trends.svg');
  static final Widget create = SvgPicture.asset('assets/icons/create.svg');
  static final Widget business = SvgPicture.asset('assets/icons/business.svg');
  static final Widget account = SvgPicture.asset('assets/icons/account.svg');
  static final Widget englishIcon = SvgPicture.asset(
    'assets/icons/english.svg',
    color: Colors.blue,
    height: 22,
    width: 22,
  );
  static final Widget tamilIcon = SvgPicture.asset(
    'assets/icons/tamil.svg',
    color: Colors.green,
    height: 22,
    width: 22,
  );
  static final Widget delete = SvgPicture.asset(
    'assets/icons/delete.svg',
    width: 22,
    height: 22,
    color: AppColorConstants.primaryColor,
  );
  static final Widget facebook = SvgPicture.asset(
    'assets/icons/facebook.svg',
    width: 22,
    height: 22,
  );
  static final Widget frame = SvgPicture.asset(
    'assets/icons/my_frame.svg',
    width: 22,
    height: 22,
    color: AppColorConstants.primaryColor,
  );
  static final Widget subscription = SvgPicture.asset(
    'assets/icons/subscription.svg',
    width: 22,
    height: 22,
    color: AppColorConstants.primaryColor,
  );
  static final Widget googleMyBusiness = SvgPicture.asset(
    'assets/icons/google_my_bns.svg',
    width: 22,
    height: 22,
  );
  static final Widget instagram = SvgPicture.asset(
    'assets/icons/instagram.svg',
    width: 22,
    height: 22,
  );
  static final Widget list = SvgPicture.asset(
    'assets/icons/ai.svg',
    width: 22,
    height: 22,
  );
  static final Widget rateUs = SvgPicture.asset(
    'assets/icons/Rate_us.svg',
    width: 22,
    height: 22,
    color: AppColorConstants.primaryColor,
  );
  static final Widget spokenEnglish = SvgPicture.asset(
    'assets/icons/spoken_eng.svg',
    width: 24,
    height: 24,
  );
  static final Widget youtube = SvgPicture.asset(
    'assets/icons/youtube.svg',
    width: 22,
    height: 22,
  );
}
