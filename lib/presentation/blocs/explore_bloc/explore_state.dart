part of 'explore_bloc.dart';

@immutable
sealed class ExploreState {}

final class BusinessInitial extends ExploreState {}

final class ExploreDataLoading extends ExploreState {}

final class ExploreDataSuccess extends ExploreState {
  final FeedPosterResponseModel data;

  ExploreDataSuccess({required this.data});
}

final class ExploreDataFailure extends ExploreState {}
