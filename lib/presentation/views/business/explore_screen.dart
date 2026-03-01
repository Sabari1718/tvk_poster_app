import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/explore_bloc/explore_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/error_view.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/poster_section.dart';
import 'package:tvk_poster/presentation/views/poster_download/poster_download_screen.dart';
import 'package:tvk_poster/presentation/blocs/my_frame_bloc/my_frame_bloc.dart';

class ExploreScreen extends StatefulWidget {
  final String frameUrl;
  const ExploreScreen({super.key, required this.frameUrl});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  @override
  void initState() {
    context.read<ExploreBloc>().add(PerformBusinessEvent());
    context.read<MyFrameBloc>().add(PerformMyFrameEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: Text(
          AppLocalizations.of(context).explore,
          style: TextStyle(color: Colors.black, fontFamily: 'Poppins-Bold'),
        ),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: BlocBuilder<MyFrameBloc, MyFrameState>(
        builder: (context, myFrameState) {
          return BlocBuilder<ExploreBloc, ExploreState>(
            builder: (context, state) {
              if (state is ExploreDataLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is ExploreDataSuccess) {
                
                

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: ListView.builder(
                    itemCount: state.data.response.feedPoster.length,
                    itemBuilder: (context, index) {
                      var poster = state.data.response.feedPoster[index];
                      bool isTablet = MediaQuery.of(context).size.width >= 600;
                      String imageUrl = poster.photo;
                      String imageUrlForDownload =
                          imageUrl.replaceFirst('thumb_', '');

                      void onPosterTap() {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PosterDownloadScreen(
                              isCreatePoster: false,
                              imageUrl: imageUrlForDownload,
                            ),
                          ),
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Stack(
                            children: [
                              PosterSection(
                                isTablet: isTablet,
                                frameUrl: widget.frameUrl,
                                imageUrl: imageUrl,
                                onPressed: onPosterTap,
                              ),
                              Positioned.fill(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: onPosterTap,
                                    splashColor: Colors.black12,
                                    highlightColor: Colors.black12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      );
                    },
                  ),
                );
              } else if (state is ExploreDataFailure) {
                return ErrorView(
                  message: 'Something went wrong.\nPlease try again.',
                  onRetry: () {
                    context.read<ExploreBloc>().add(PerformBusinessEvent());
                  },
                );
              }
              return Container();
            },
          );
        },
      ),
    );
  }
}
