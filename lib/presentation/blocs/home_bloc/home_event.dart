part of 'home_bloc.dart';

@immutable
sealed class HomeEvent {}

final class PerformHomeEvent extends HomeEvent {
  final String categoryId;

  PerformHomeEvent(this.categoryId);

}
