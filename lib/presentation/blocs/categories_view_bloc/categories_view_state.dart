part of 'categories_view_bloc.dart';

@immutable
sealed class CategoriesViewState {}

final class CategoriesViewInitial extends CategoriesViewState {}


final class CategoriesDataLoading extends CategoriesViewState {}

final class CategoriesDataSuccess extends CategoriesViewState {}

final class CategoriesDataFailure extends CategoriesViewState {}


