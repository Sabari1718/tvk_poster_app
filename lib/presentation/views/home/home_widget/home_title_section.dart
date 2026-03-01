import 'package:flutter/material.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';

class HomeTitleSection extends StatelessWidget {
  final String title;
  final VoidCallback onPress;

  const HomeTitleSection({
    super.key,
    required this.title,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 22 : 18,
              fontFamily: 'Poppins-SemiBold',
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        TextButton(
          onPressed: onPress,
          style: TextButton.styleFrom(
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            AppLocalizations.of(context).viewAll,
            style: TextStyle(fontSize: isTablet ? 18 : 16),
          ),
        ),
      ],
    );
  }
}