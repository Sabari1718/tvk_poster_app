import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:tvk_poster/presentation/common_widgets/red_yellow_text.dart';

class CategoryCard extends StatelessWidget {
  final String ctryImageUrl;
  final String ctryName;
  final String? ctryId;
  final String? selectedCtryId;
  final void Function(String category) onPress;

  const CategoryCard({
    super.key,
    required this.ctryImageUrl,
    required this.ctryName,
    required this.ctryId,
    this.selectedCtryId,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 600;

    final cardWidth = isTablet ? width * 0.22 : width * 0.34;
    final avatarRadius = isTablet ? 42.0 : 40.0;

    final bool isSelected = ctryId == selectedCtryId;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: cardWidth,
        child: GestureDetector(
          onTap: () => onPress(ctryId!),
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade100,

              /// ✅ RED BORDER WHEN SELECTED
              border: isSelected
                  ? Border.all(
                color: Colors.red,
                width: 3,
              )
                  : Border.all(
                color: Colors.transparent,
              ),

              /// ✅ SHADOW
              boxShadow: isSelected
                  ? [
                BoxShadow(
                  color: Colors.red.withOpacity(0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
                  : [],
            ),

            /// ✅ OVERFLOW FIX COLUMN
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                /// ✅ IMAGE FIX (NO OVERFLOW EVER)
                SizedBox(
                  height: avatarRadius * 2,
                  width: avatarRadius * 2,
                  child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: ctryImageUrl,
                        fit: BoxFit.contain,

                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade200,
                        child: const Center(
                          child:
                          CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),

                      errorWidget: (_, __, ___) => Image.asset(
                        'assets/images/app_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                /// ✅ TEXT OVERFLOW FIX
                RedYellowText(
                  text: ctryName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}