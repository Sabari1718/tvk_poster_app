import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/trends_bloc/trends_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/error_view.dart';
import 'package:tvk_poster/presentation/cubit/category_selection_cubit/category_selection_cubit.dart';
import 'package:tvk_poster/presentation/views/poster_download/poster_download_screen.dart';

class MyPostScreen extends StatefulWidget {
  const MyPostScreen({super.key});

  @override
  State<MyPostScreen> createState() => _MyPostScreenState();
}

class _MyPostScreenState extends State<MyPostScreen> {
  late ScrollController _scrollController;

  int _page = 1;
  bool _isFetching = false;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    context.read<TrendsBloc>().add(
      PerformTrendsEvent(pageNum: _page.toString()),
    );
  }

  

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<TrendsBloc>().state;

      if (state is TrendsDataSuccess &&
          !state.isLoadingMore &&
          !state.hasReachedMax &&
          !_isFetching) {
        _isFetching = true;
        _page++;
        context.read<TrendsBloc>().add(
          PerformTrendsEvent(pageNum: _page.toString()),
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 600;
    final size = isTablet ? width * 0.25 : width * 0.42;

    return BlocProvider(
      create: (_) => CategorySelectionCubit(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          scrolledUnderElevation: 0,
          title: Text(
            AppLocalizations.of(context).myPost,
            style: TextStyle(color: Colors.black, fontFamily: 'Poppins-Bold'),
          ),
          backgroundColor: Colors.white,
        ),
        body: BlocBuilder<TrendsBloc, TrendsState>(
          builder: (context, state) {
            if (state is TrendsDataLoading && _page == 1) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is TrendsDataSuccess) {
              _isFetching = false;

              return GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount:
                    state.trendsData.response.requestData.data.length +
                    (state.isLoadingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index ==
                      state.trendsData.response.requestData.data.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }

                  final item =
                      state.trendsData.response.requestData.data[index];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PosterDownloadScreen(
                            isCreatePoster: false,
                            imageUrl: item.photo.replaceFirst('thumb_', ''),
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: item.photo,
                        width: size,
                        height: size,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.error),
                        ),
                      ),
                    ),
                  );
                },
              );
            }

            if (state is TrendsDataFailure) {

              return ErrorView(
                message: 'Something went wrong.\nPlease try again.',
                onRetry: () {
                  _page = 1;
                  context.read<TrendsBloc>().add(
                    PerformTrendsEvent(pageNum: _page.toString()),
                  );
                },
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
