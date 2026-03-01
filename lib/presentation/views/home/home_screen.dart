import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/presentation/views/account/account_screen.dart';
import 'package:tvk_poster/presentation/views/business/explore_screen.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/home_ads_banner.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/home_bloc/home_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/error_view.dart';
import 'package:tvk_poster/presentation/cubit/language_cubit/language_cubit.dart';
import 'package:tvk_poster/presentation/views/categories/categories_view.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/category_grid.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/custom_home_screen_app_bar.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/feed_poster_list.dart';
import 'package:tvk_poster/presentation/views/home/home_widget/today_poster_list.dart';
import 'package:tvk_poster/presentation/views/home/view_all_screen.dart';
import 'package:tvk_poster/presentation/views/poster_download/poster_download_screen.dart';
import 'package:tvk_poster/presentation/blocs/my_frame_bloc/my_frame_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late SharedPreferences prefs;
  File? _localFrames;

  @override
  void initState() {
    super.initState();
    _initPrefs();
    context.read<HomeBloc>().add(PerformHomeEvent(''));
  }

  Future<void> _initPrefs() async {
    prefs = await SharedPreferences.getInstance();
    try {
      final directory = await getApplicationDocumentsDirectory();
      final framesDir = Directory('${directory.path}/generated_frames');

      if (await framesDir.exists()) {
        final List<File> files = framesDir
            .listSync()
            .whereType<File>() // ✅ ensures only File objects
            .where((file) => file.path.endsWith('.png'))
            .toList();

        if (files.isNotEmpty) {
          // Sort newest first
          files.sort(
                (a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()),
          );

          setState(() {
            _localFrames = files.first; // newest file
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading frames: $e");
    }
  }

  bool get isTablet => MediaQuery.of(context).size.width >= 600;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.backgroundColor,
      appBar: CustomHomeScreenAppBar(
        languageOnPress: () => _showLanguageDialog(),
        accountOnPress: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AccountScreen()),
          );
        },
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeInitial || state is HomeLoading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is HomeSuccess) {
            String effectiveFrame = state.homeData.response.frameDesign;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 14),
              child: Column(
                children: [
                  state.homeData.response.todayPosters.isNotEmpty
                      ? TodayPosterList(
                    todayPosterList: state.homeData.response.todayPosters,
                    sampleFrame: _localFrames != null
                        ? _localFrames!.path
                        : effectiveFrame,
                    viewAllTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ViewAllScreen(
                            screenName: AppLocalizations.of(
                              context,
                            ).todayPoster,
                            frameUrl: _localFrames != null
                                ? _localFrames!.path
                                : effectiveFrame,
                          ),
                        ),
                      );
                    },
                    onPosterTap: (poster) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PosterDownloadScreen(
                            isCreatePoster: false,
                            imageUrl: poster.photo.replaceFirst(
                              'thumb_',
                              '',
                            ),
                          ),
                        ),
                      );
                    },
                  )
                      : SizedBox.shrink(),
                  const SizedBox(height: 10),
                  HomeAdsBanner(banners: state.homeData.response.banners),
                  // const SizedBox(height: 10,),
                  state.homeData.response.feedPoster.isNotEmpty
                      ? FeedPosterList(
                    feedPoster: state.homeData.response.feedPoster,
                    sampleFrame: _localFrames != null
                        ? _localFrames!.path
                        : effectiveFrame,

                    viewAllTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ExploreScreen(
                            frameUrl: _localFrames != null
                                ? _localFrames!.path
                                : effectiveFrame,
                          ),
                        ),
                      );
                    },
                    onPosterTap: (poster) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PosterDownloadScreen(
                            isCreatePoster: false,
                            imageUrl: poster.photo.replaceFirst(
                              'thumb_',
                              '',
                            ),
                          ),
                        ),
                      );
                    },
                  )
                      : SizedBox.shrink(),
                  CategoryGrid(
                    categoriesData: state.homeData.response.categoryData,
                    onPress: (category) {
                      // pass the current category
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CategoriesView(ctryId: category.id.toString()),
                        ),
                      );
                    },
                    onViewAll: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CategoriesView(ctryId: '0'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          }
          if (state is HomeFailure) {
            return ErrorView(
              message: state.error,
              onRetry: () {
                context.read<HomeBloc>().add(PerformHomeEvent(''));
              },
            );
          }
          return Container();
        },
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (_) => BlocBuilder<LanguageCubit, Locale>(
        builder: (context, currentLocale) {
          final isTamil = currentLocale.languageCode == 'ta';

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Select Language'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('English'),
                  trailing: !isTamil
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () async {
                    context.read<LanguageCubit>().changeLanguage(false);
                    // Optional: refresh home data in the correct language
                    context.read<HomeBloc>().add(PerformHomeEvent(''));
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text('Tamil'),
                  trailing: isTamil
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () async {
                    context.read<LanguageCubit>().changeLanguage(true);
                    context.read<HomeBloc>().add(PerformHomeEvent(''));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
