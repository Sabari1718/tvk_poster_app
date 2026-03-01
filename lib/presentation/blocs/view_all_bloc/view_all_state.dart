part of 'view_all_bloc.dart';

@immutable
sealed class ViewAllState {}

final class ViewAllInitial extends ViewAllState {}

final class TodayPosterLoading extends ViewAllState {}

final class TodayPosterSuccess extends ViewAllState {
  final List<ViewAllTodayPoster> todayPosters;

  TodayPosterSuccess({required this.todayPosters});
}

final class TodayPosterFailure extends ViewAllState {
  final String message;

  TodayPosterFailure({required this.message});
}

// 🔥 FEED STATES FIXED

final class FeedPosterLoading extends ViewAllState {}

final class FeedPosterSuccess extends ViewAllState {
  final List<ViewAllTodayPoster> feedPosters;

  FeedPosterSuccess({required this.feedPosters});
}

final class FeedPosterFailure extends ViewAllState {
  final String message;

  FeedPosterFailure({required this.message});
}