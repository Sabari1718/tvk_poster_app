import 'package:flutter/material.dart';
import 'package:tvk_poster/data/models/home_model.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/home_title_section.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/poster_card.dart';

class FeedPosterList extends StatelessWidget {
  final List<SimplePoster> feedPoster;
  final String sampleFrame;
  final void Function(SimplePoster poster) onPosterTap;
  final VoidCallback viewAllTap;

  const FeedPosterList({
    super.key,
    required this.feedPoster,
    required this.onPosterTap,
    required this.sampleFrame,
    required this.viewAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeTitleSection(
          title: AppLocalizations.of(context).feedPoster,
          onPress: viewAllTap,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: isTablet ? 260 : 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: feedPoster.length,
            itemBuilder: (_, index) {
              final data = feedPoster[index];
              return Padding(
                padding: EdgeInsets.only(right: 12),
                child: PosterCard(
                  showBadge: false,
                  imageUrl: data.photo,
                  sampleFrame: sampleFrame,
                  onPress: () => onPosterTap(data),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
