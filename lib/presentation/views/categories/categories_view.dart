import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/presentation/blocs/categories_poster_bloc/categories_posters_bloc.dart';
import 'package:tvk_poster/presentation/views/categories/Widget/category_card.dart';
import 'package:tvk_poster/presentation/views/poster_download/poster_download_screen.dart';

class CategoriesView extends StatefulWidget {
  final String? ctryId;
  const CategoriesView({super.key, this.ctryId});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  late ScrollController _scrollController;
  int _page = 1;
  String? _selectedCtryId; // Now managed locally

  @override
  void initState() {
    super.initState();
    _selectedCtryId = widget.ctryId; // Initial from navigation

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Initial load
    _loadPosters(page: 1, categoryId: _selectedCtryId);
  }

  void _loadPosters({required int page, String? categoryId}) {
    context.read<CategoriesPostersBloc>().add(
      GetCategoryPosterEvent(pageNum: page.toString(), ctryId: categoryId),
    );
  }

  void _onCategoryTap(String newCategoryId) {
    if (_selectedCtryId == newCategoryId) return;

    setState(() {
      _selectedCtryId = newCategoryId;
      _page = 1; // Reset pagination
    });

    // Fresh load for new category
    _loadPosters(page: 1, categoryId: newCategoryId);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<CategoriesPostersBloc>().state;

      if (state is CategoriesPostersSuccess &&
          !state.isLoadingMore &&
          !state.hasReachedMax) {
        _page++;
        _loadPosters(page: _page, categoryId: _selectedCtryId);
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

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: const Text(
          'Categories',
          style: TextStyle(color: Colors.black, fontFamily: 'Poppins-Bold'),
        ),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: BlocBuilder<CategoriesPostersBloc, CategoriesPostersState>(
        builder: (context, state) {
          if (state is CategoriesPostersLoading && _page == 1) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CategoriesPostersSuccess) {
            return Column(
              children: [
                // Horizontal Categories
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: SizedBox(
                    height: size,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount:
                          state.categoriesPosterData.response.categories.length,
                      itemBuilder: (context, index) {
                        final ctryData = state
                            .categoriesPosterData
                            .response
                            .categories[index];

                        return CategoryCard(
                          onPress: _onCategoryTap, // Correct callback
                          ctryImageUrl: ctryData.photo,
                          ctryName: ctryData.title,
                          ctryId: ctryData.categoryId
                              .toString(), // adjust if field name differs
                          selectedCtryId: _selectedCtryId,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Grid of Posters
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: GridView.builder(
                      controller: _scrollController,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 4 / 5, // ⭐ FULL POSTER FIT
                      ),
                      itemCount:
                          state
                              .categoriesPosterData
                              .response
                              .catPosters
                              .data
                              .length +
                          (state.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index ==
                            state
                                .categoriesPosterData
                                .response
                                .catPosters
                                .data
                                .length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }

                        final item = state
                            .categoriesPosterData
                            .response
                            .catPosters
                            .data[index];

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PosterDownloadScreen(
                                  isCreatePoster: false,
                                  imageUrl: item.photo.replaceFirst(
                                    'thumb_',
                                    '',
                                  ),
                                ),
                              ),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: item.photo,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                            placeholder: (context, url) => Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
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
                    ),
                  ),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
