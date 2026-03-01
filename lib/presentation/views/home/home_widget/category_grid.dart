import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:tvk_poster/data/models/home_model.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/home_title_section.dart';

class CategoryGrid extends StatelessWidget {
  final List<CategoryData> categoriesData;
  final void Function(CategoryData category) onPress;
  final VoidCallback onViewAll;

  const CategoryGrid({
    super.key,
    required this.categoriesData,
    required this.onPress,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// ---------- TITLE ----------
        HomeTitleSection(
          title: AppLocalizations.of(context).categories,
          onPress: onViewAll,
        ),

        const SizedBox(height: 10),

        /// ---------- CATEGORY GRID ----------
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate:
          const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 160,
            crossAxisSpacing: 10,
            mainAxisSpacing: 7,
            childAspectRatio: 0.7,
          ),
          itemCount: categoriesData.length,
          itemBuilder: (_, index) {
            final data = categoriesData[index];

            return GestureDetector(
              onTap: () => onPress(data),
              child: Column(
                children: [

                  /// CATEGORY IMAGE
                  AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: data.photo,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) =>
                            Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.error),
                            ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// ✅ CATEGORY TITLE (BLACK COLOR FIX)
                  Text(
                    data.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isTablet ? 15 : 14,
                      color: Colors.black, // ✅ MAIN FIX
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}