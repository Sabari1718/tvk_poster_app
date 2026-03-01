import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:tvk_poster/presentation/common_widgets/red_yellow_text.dart';

class PosterCard extends StatelessWidget {
  final bool showBadge;
  final String imageUrl;
  final String sampleFrame;
  final String? badgeTime;
  final VoidCallback onPress;

  const PosterCard({
    super.key,
    this.showBadge = false,
    required this.imageUrl,
    this.badgeTime,
    required this.onPress,
    required this.sampleFrame,
  });

  /// ✅ TVK FRAME
  String get tvkFrame =>
      "https://tvkposter.in/uploads/tvk_frame.png";

  /// cache breaker
  String cacheBreak(String url) {
    return "$url?v=${DateTime.now().millisecondsSinceEpoch}";
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 600;

    final cardWidth = isTablet ? width * 0.25 : width * 0.44;
    final cardHeight = cardWidth * 1.35; // ✅ poster ratio fix

    return GestureDetector(
      onTap: onPress,
      child: Container(
        width: cardWidth,
        height: cardHeight,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [

              /// ✅ MAIN POSTER IMAGE (NO CROP FIX)
              Positioned.fill(
                child: Container(
                  color: Colors.black,
                  child: CachedNetworkImage(
                    imageUrl: cacheBreak(imageUrl),
                    fit: BoxFit.contain, // ✅ MAIN FIX
                    alignment: Alignment.center,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    errorWidget: (_, __, ___) =>
                    const Icon(Icons.error),
                  ),
                ),
              ),

              /// ✅ FRAME OVERLAY (BOTTOM PERFECT)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: CachedNetworkImage(
                  imageUrl: cacheBreak(tvkFrame),
                  fit: BoxFit.fitWidth,
                  placeholder: (_, __) =>
                  const SizedBox(),
                  errorWidget: (_, __, ___) =>
                  const SizedBox(),
                ),
              ),

              /// ✅ BADGE
              if (showBadge)
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: _badge(
                    badgeTime ?? "",
                    const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, BorderRadiusGeometry borderRadius) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: borderRadius,
      ),
      child: RedYellowText(
        text: text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}