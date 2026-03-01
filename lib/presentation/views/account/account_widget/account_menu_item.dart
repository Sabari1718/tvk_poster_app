import 'package:flutter/material.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';

class AccountMenuItem extends StatelessWidget {
  final dynamic icon; // Can be IconData or Widget or String
  final String title;
  final VoidCallback onTap;

  const AccountMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  Widget _buildIcon() {
    if (icon is IconData) {
      // Material Icon
      return Icon(
        icon as IconData,
        color: AppColorConstants.primaryColor,
        size: 22,
      );
    } else if (icon is Widget) {
      icon;
      return icon as Widget;
    } else {
      return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(width: 0.5, color: AppColorConstants.primaryColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(5),
              ),
              child: _buildIcon(),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontFamily: 'Poppins-Medium',
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
