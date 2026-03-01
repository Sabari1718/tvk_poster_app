import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';

class CustomHomeScreenAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback languageOnPress;
  final VoidCallback accountOnPress;

  const CustomHomeScreenAppBar({
    super.key,
    required this.languageOnPress,
    required this.accountOnPress,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,

      /// ✅ LEFT SIDE ACCOUNT
      leadingWidth: 80,
      leading: GestureDetector(
        onTap: accountOnPress,
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/icons/account.svg',
                height: 24,
                width: 24,
              ),
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context).account,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),

      /// ✅ CENTER LOGO
      centerTitle: true,
      title: Image.asset(
        'assets/images/tvk_logo.png',
        height: 45,
        fit: BoxFit.contain,
      ),

      /// ✅ RIGHT SIDE ICONS
      actions: [

        /// 🌐 LANGUAGE
        GestureDetector(
          onTap: languageOnPress,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/translate.svg',
                  height: 24,
                  width: 24,
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context).language,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),

        /// ✏ EDIT FRAME
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/editFrame');
          },
          child: const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.edit, color: Colors.black, size: 24),
                SizedBox(height: 2),
                Text(
                  "Edit Frame",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],

      iconTheme: const IconThemeData(color: Colors.black),
    );
  }
}