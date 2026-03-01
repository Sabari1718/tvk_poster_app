part of 'categories_posters_bloc.dart';

@immutable
sealed class CategoriesPostersState {}

final class CategoriesPostersInitial extends CategoriesPostersState {}

final class CategoriesPostersLoading extends CategoriesPostersState {}

final class CategoriesPostersSuccess extends CategoriesPostersState {
  final CategoryPosterResponseModel categoriesPosterData;
  final bool isLoadingMore;
  final bool hasReachedMax;

  CategoriesPostersSuccess({
    required this.categoriesPosterData,
    this.isLoadingMore = false,
    this.hasReachedMax = false,
  });

  CategoriesPostersSuccess copyWith({
    CategoryPosterResponseModel? categoriesPosterData,
    bool? isLoadingMore,
    bool? hasReachedMax,
  }) {
    return CategoriesPostersSuccess(
      categoriesPosterData: categoriesPosterData ?? this.categoriesPosterData,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

final class CategoriesPostersFailure extends CategoriesPostersState {}
