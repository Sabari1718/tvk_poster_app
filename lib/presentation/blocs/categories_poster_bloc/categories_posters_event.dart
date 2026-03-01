part of 'categories_posters_bloc.dart';

@immutable
sealed class CategoriesPostersEvent {}

final class GetCategoryPosterEvent extends CategoriesPostersEvent {
  final String pageNum;
  final String? ctryId;

  GetCategoryPosterEvent({required this.pageNum, this.ctryId});
}
