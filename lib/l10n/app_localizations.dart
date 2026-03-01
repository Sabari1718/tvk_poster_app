import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(
        context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
  _AppLocalizationsDelegate();

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'todayPoster': 'Today Poster',
      'feedPoster': 'Feed Poster',
      'categories': 'Categories',
      'viewAll': 'View All',
      'myPost': 'My Post',
      'create': 'Create',
      'next': 'Next',
      'gallery': 'Gallery',
      'account': 'Account',
      'myAccount': 'My Account',
      'notSignedIn': 'You are not signed in',
      'signIn': 'Sign In',
      'signOut': 'Sign Out',
      'home': 'Home',
      'language': 'Language',
      'support': 'Support',
      'download': 'Download',
      'login': 'Login',
      'logout': 'Log out',
      'enterNumber': 'Enter your number',
      'enterPassword': 'Enter your password',
      'forgetPassword': 'Forgot Password',
      'dontHaveAccount': "Don't have an account",
      'createAccount': 'Create Account',
      'fullName': 'Full Name',
      'phoneNumber': 'Phone number',
      'password': 'Password',
      'register': 'Register',
      'alreadyHaveAccount': 'Already have an account',
      'frames': 'Frames',
      'myFrame': 'My Frame',
      'deleteAccount': 'Delete Account',
      'privacyPolicy': 'Privacy Policy',
      'termsOfUse': 'Terms of Use',
      'cancel': 'Cancel',
      'logoutConfirm': 'Are you sure you want to logout',
      'signInMessage':
      'Sign in to access your account, manage your profile, and enjoy all features.',
      'explore': 'Explore',
      'warningTitle': 'Warning: this action is permanent',
      'warningDescription':
      'Deleting your account will permanently remove all your data',
      'profileInformation': 'Your profile information',
      'savedFramesAndPosters': 'All saved frames and posters',
      'preferencesAndSettings': 'All preferences and settings',
      'beforeYouGo': 'Before you go',
      'leaveSorryMessage':
      'We are sorry to see you leave. Your feedback helps us improve.',
      'feedbackSection': 'Feedback Section',
      'reasonForLeaving': 'Reason for leaving',
      'tellUsWhyLeaving': 'Tell us why you are leaving',
      'feedbackValueMessage':
      'Your feedback is valuable to us and will help improve our service',
      'actionButtons': 'Action Buttons',
      'subscription': 'Subscription',
      'contactUs': 'Contact Us',
      'share': 'Share',

      /// ✅ SUBSCRIPTION
      'noPlans': 'No plans available',
      'choosePlan': 'Choose Plan',
      'subscribe': 'Subscribe',
      'failedLoad': 'Failed to load',
      'somethingWrong': 'Something went wrong',
      'subscriptionPlans': 'Subscription Plans',
      'detail': 'Detail',
      'billingInformation': 'Billing Information',
      'plan': 'Plan',
      'amountPaid': 'Amount Paid',
      'nextBillingDate': 'Next Billing Date',
      'description': 'Description',
      'plan1Month': '1 Month',
      'plan6Months': '6 Months',
      'plan1Year': '1 Year',
      'days30': '30 Days',
      'days180': '180 Days',
      'days365': '365 Days',
      'descFramesCount': 'Number of frames (5 Design frames)',
      'descImportantDays': 'Important days & events',
      'descWhatsappStatus': 'Daily WhatsApp status',
      'descUnlimitedDownloads': 'Unlimited downloads',
    },

    'ta': {
      'todayPoster': 'இன்றைய போஸ்டர்',
      'feedPoster': 'போஸ்டர் பதிவுகள்',
      'categories': 'வகைகள்',
      'viewAll': 'மேலும் காண',
      'myPost': 'எனது பதிவு',
      'create': 'உருவாக்கு',
      'next': 'அடுத்து',
      'gallery': 'கேலரி',
      'account': 'கணக்கு',
      'myAccount': 'எனது கணக்கு',
      'notSignedIn': 'நீங்கள் உள்நுழையவில்லை',
      'signIn': 'உள்நுழை',
      'signOut': 'வெளியேறு',
      'home': 'முகப்பு',
      'language': 'மொழி',
      'support': 'உதவி',
      'download': 'பதிவிறக்க',
      'login': 'உள்நுழை',
      'logout': 'வெளியேறு',
      'enterNumber': 'உங்கள் எண்ணை உள்ளிடவும்',
      'enterPassword': 'உங்கள் பாஸ்வேர்ட் உள்ளிடவும்',
      'forgetPassword': 'பாஸ்வேர்ட் மறந்துவிட்டீர்களா',
      'dontHaveAccount': 'கணக்கு இல்லையா',
      'createAccount': 'கணக்கை உருவாக்கு',
      'fullName': 'முழுப் பெயர்',
      'phoneNumber': 'தொலைபேசி எண்',
      'password': 'பாஸ்வேர்ட்',
      'register': 'பதிவு செய்',
      'alreadyHaveAccount': 'ஏற்கனவே கணக்கு உள்ளதா',
      'frames': 'பிரேம்கள்',
      'myFrame': 'எனது பிரேம்',
      'deleteAccount': 'கணக்கை நீக்கு',
      'privacyPolicy': 'தனியுரிமைக் கொள்கை',
      'termsOfUse': 'பயன்பாட்டு விதிமுறைகள்',
      'cancel': 'இல்லை',
      'logoutConfirm': 'நீங்கள் வெளியேற விரும்புகிறீர்களா',
      'explore': 'ஆராய்வது',
      'warningTitle': 'எச்சரிக்கை: இந்த செயல் நிரந்தரமானது',
      'warningDescription':
      'உங்கள் கணக்கை நீக்குவது, உங்கள் அனைத்து தரவுகளையும் நிரந்தரமாக அகற்றும்',
      'profileInformation': 'உங்கள் சுயவிவரத் தகவல்கள்',
      'savedFramesAndPosters':
      'சேமிக்கப்பட்ட அனைத்து படங்கள் மற்றும் போஸ்டர்கள்',
      'preferencesAndSettings': 'அனைத்து விருப்பங்கள் மற்றும் அமைப்புகள்',
      'beforeYouGo': 'செல்லும் முன்',
      'leaveSorryMessage':
      'நீங்கள் வெளியேறுவது வருந்தத்தக்கது.',
      'feedbackSection': 'கருத்துப் பகுதி',
      'reasonForLeaving': 'வெளியேறும் காரணம்',
      'tellUsWhyLeaving': 'நீங்கள் ஏன் வெளியேறுகிறீர்கள் என்பதை கூறுங்கள்',
      'feedbackValueMessage':
      'உங்கள் கருத்துக்கள் எங்களுக்கு மதிப்புடையவை',
      'actionButtons': 'செயல் பொத்தான்கள்',
      'subscription': 'சந்தா',
      'contactUs': 'தொடர்பு கொள்ள',
      'share': 'பகிர்',

      /// ✅ SUBSCRIPTION
      'noPlans': 'திட்டங்கள் இல்லை',
      'choosePlan': 'திட்டத்தை தேர்வு செய்க',
      'subscribe': 'சந்தா செய்க',
      'failedLoad': 'ஏற்ற முடியவில்லை',
      'somethingWrong': 'ஏதோ தவறு ஏற்பட்டது',
      'subscriptionPlans': 'சந்தா திட்டங்கள்',
      'detail': 'விவரம்',
      'billingInformation': 'பில்லிங் தகவல்',
      'plan': 'திட்டம்',
      'amountPaid': 'செலுத்திய தொகை',
      'nextBillingDate': 'அடுத்த பில் தேதி',
      'description': 'விளக்கம்',
      'plan1Month': '1 மாதம்',
      'plan6Months': '6 மாதம்',
      'plan1Year': '1 ஆண்டு',
      'days30': '30 நாட்கள்',
      'days180': '180 நாட்கள்',
      'days365': '365 நாட்கள்',
      'descFramesCount': 'பிரேம்கள் எண்ணிக்கை (5 Design பிரேம்கள்)',
      'descImportantDays': 'முக்கியமான நாட்கள் & நிகழ்வு',
      'descWhatsappStatus': 'தினசரி WhatsApp ஸ்டேட்டஸ்',
      'descUnlimitedDownloads': 'எண்ணற்ற பதிவிறக்கங்கள்',
    },
  };

  String _text(String key) =>
      _localizedValues[locale.languageCode]?[key] ??
          _localizedValues['en']![key]!;

  /// ================= GETTERS =================

  String get todayPoster => _text('todayPoster');
  String get feedPoster => _text('feedPoster');
  String get categories => _text('categories');
  String get viewAll => _text('viewAll');
  String get myPost => _text('myPost');
  String get create => _text('create');
  String get next => _text('next');
  String get gallery => _text('gallery');
  String get account => _text('account');
  String get myAccount => _text('myAccount');
  String get notSignedIn => _text('notSignedIn');
  String get signIn => _text('signIn');
  String get signOut => _text('signOut');
  String get home => _text('home');
  String get language => _text('language');
  String get support => _text('support');
  String get download => _text('download');
  String get login => _text('login');
  String get logout => _text('logout');
  String get enterNumber => _text('enterNumber');
  String get enterPassword => _text('enterPassword');
  String get forgetPassword => _text('forgetPassword');
  String get dontHaveAccount => _text('dontHaveAccount');
  String get createAccount => _text('createAccount');
  String get fullName => _text('fullName');
  String get phoneNumber => _text('phoneNumber');
  String get password => _text('password');
  String get register => _text('register');
  String get alreadyHaveAccount => _text('alreadyHaveAccount');
  String get frames => _text('frames');
  String get myFrame => _text('myFrame');
  String get deleteAccount => _text('deleteAccount');
  String get privacyPolicy => _text('privacyPolicy');
  String get termsOfUse => _text('termsOfUse');
  String get cancel => _text('cancel');
  String get logoutConfirm => _text('logoutConfirm');
  String get explore => _text('explore');
  String get signInMessage => _text('signInMessage');
  String get warningTitle => _text('warningTitle');
  String get warningDescription => _text('warningDescription');
  String get beforeYouGo => _text('beforeYouGo');
  String get leaveSorryMessage => _text('leaveSorryMessage');
  String get feedbackSection => _text('feedbackSection');
  String get reasonForLeaving => _text('reasonForLeaving');
  String get tellUsWhyLeaving => _text('tellUsWhyLeaving');
  String get feedbackValueMessage => _text('feedbackValueMessage');
  String get actionButtons => _text('actionButtons');
  String get profileInformation => _text('profileInformation');
  String get savedFramesAndPosters => _text('savedFramesAndPosters');
  String get preferencesAndSettings => _text('preferencesAndSettings');
  String get subscription => _text('subscription');
  String get contactUs => _text('contactUs');
  String get share => _text('share');

  /// ✅ SUBSCRIPTION GETTERS
  String get noPlans => _text('noPlans');
  String get choosePlan => _text('choosePlan');
  String get subscribe => _text('subscribe');
  String get failedLoad => _text('failedLoad');
  String get somethingWrong => _text('somethingWrong');
  String get subscriptionPlans => _text('subscriptionPlans');
  String get detail => _text('detail');
  String get billingInformation => _text('billingInformation');
  String get plan => _text('plan');
  String get amountPaid => _text('amountPaid');
  String get nextBillingDate => _text('nextBillingDate');
  String get description => _text('description');
  String get plan1Month => _text('plan1Month');
  String get plan6Months => _text('plan6Months');
  String get plan1Year => _text('plan1Year');
  String get days30 => _text('days30');
  String get days180 => _text('days180');
  String get days365 => _text('days365');
  String get descFramesCount => _text('descFramesCount');
  String get descImportantDays => _text('descImportantDays');
  String get descWhatsappStatus => _text('descWhatsappStatus');
  String get descUnlimitedDownloads => _text('descUnlimitedDownloads');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ta'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}