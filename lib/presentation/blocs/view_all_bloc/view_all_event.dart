part of 'view_all_bloc.dart';

@immutable
sealed class ViewAllEvent {}

class FetchTodayPostersEvent extends ViewAllEvent {}

class FetchFeedPostersEvent extends ViewAllEvent {} // 🔥 NEW