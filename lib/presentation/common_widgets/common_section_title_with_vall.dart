import 'package:flutter/material.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';

class CommonSectionTitleWithVall extends StatelessWidget {
  CommonSectionTitleWithVall({
    super.key,
    required this.title,
    this.onPress,
    required this.isNeedViewAll,
  });
  final String title;
  VoidCallback? onPress;
  final bool isNeedViewAll;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        if (isNeedViewAll)
          TextButton(
            onPressed: onPress,
            child: Row(
              children: [
                Text(
                  'View all',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColorConstants.primaryColor,
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
      ],
    );
  }
}
