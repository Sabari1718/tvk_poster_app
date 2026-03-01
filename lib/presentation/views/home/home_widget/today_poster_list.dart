import 'package:flutter/material.dart';
import 'package:tvk_poster/data/models/home_model.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/home_title_section.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/poster_card.dart';

class TodayPosterList extends StatelessWidget {
  final List<TodayPoster> todayPosterList;
  final VoidCallback viewAllTap;
  final String sampleFrame;
  final String? fileFrame; 

  final void Function(TodayPoster poster) onPosterTap;

  const TodayPosterList({
    super.key,
    required this.todayPosterList,
    required this.onPosterTap,
    required this.viewAllTap,
    required this.sampleFrame,
    this.fileFrame
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeTitleSection(
          title: AppLocalizations.of(context).todayPoster,
          onPress: viewAllTap,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: isTablet ? 260 : 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: todayPosterList.length,
            itemBuilder: (context, index) {
              final posterData = todayPosterList[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: PosterCard(
                  onPress: () => onPosterTap(posterData),
                  showBadge: true,
                  imageUrl: posterData.photo,
                  badgeTime: posterData.posterDate,
                  sampleFrame: sampleFrame,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
