import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/error_view.dart';
import 'package:tvk_poster/presentation/blocs/view_all_bloc/view_all_bloc.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/poster_section.dart';
import 'package:tvk_poster/presentation/views/poster_download/poster_download_screen.dart';
import 'package:tvk_poster/presentation/blocs/my_frame_bloc/my_frame_bloc.dart';

class ViewAllScreen extends StatefulWidget {
  final String screenName;
  final String frameUrl;

  const ViewAllScreen({
    super.key,
    required this.screenName,
    required this.frameUrl,
  });

  @override
  State<ViewAllScreen> createState() => _ViewAllScreenState();
}

class _ViewAllScreenState extends State<ViewAllScreen> {
  @override
  void initState() {
    super.initState();

    print("Screen Name: ${widget.screenName}");

    if (widget.screenName.toLowerCase().contains('feed')) {
      context.read<ViewAllBloc>().add(FetchFeedPostersEvent());
    } else {
      context.read<ViewAllBloc>().add(FetchTodayPostersEvent());
    }

    context.read<MyFrameBloc>().add(PerformMyFrameEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.screenName),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: BlocBuilder<MyFrameBloc, MyFrameState>(
        builder: (context, myFrameState) {
          return BlocBuilder<ViewAllBloc, ViewAllState>(
            builder: (context, state) {

              print("Current ViewAll State: ${state.runtimeType}");

              if (state is TodayPosterLoading ||
                  state is FeedPosterLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              String effectiveFrame = widget.frameUrl;

              if (myFrameState is MyFrameSuccess &&
                  myFrameState.myFrame.response.requestData.isNotEmpty) {
                effectiveFrame =
                    myFrameState.myFrame.response.requestData.first.photo;
              }

              /// ================= TODAY =================
              if (state is TodayPosterSuccess) {
                final posters = state.todayPosters;

                return _buildPosterList(posters, effectiveFrame);
              }

              /// ================= FEED =================
              if (state is FeedPosterSuccess) {
                final posters = state.feedPosters;

                return _buildPosterList(posters, effectiveFrame);
              }

              if (state is TodayPosterFailure ||
                  state is FeedPosterFailure) {
                return ErrorView(
                  message: 'Something went wrong.',
                  onRetry: () {
                    if (widget.screenName
                        .toLowerCase()
                        .contains('feed')) {
                      context
                          .read<ViewAllBloc>()
                          .add(FetchFeedPostersEvent());
                    } else {
                      context
                          .read<ViewAllBloc>()
                          .add(FetchTodayPostersEvent());
                    }
                  },
                );
              }

              return const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }

  Widget _buildPosterList(List posters, String effectiveFrame) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: ListView.builder(
        itemCount: posters.length,
        itemBuilder: (context, index) {
          final poster = posters[index];
          final isTablet = MediaQuery.of(context).size.width >= 600;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PosterSection(
              isTablet: isTablet,
              frameUrl: effectiveFrame,
              imageUrl: poster.photo,
              onPressed: () {
                final cleanedImageUrl = poster.photo.replaceFirst('thumb_', '');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PosterDownloadScreen(
                      isCreatePoster: false,
                      imageUrl: cleanedImageUrl,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}