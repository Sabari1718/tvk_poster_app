part of 'trends_bloc.dart';

@immutable
sealed class TrendsEvent {}


final class PerformTrendsEvent extends TrendsEvent {
  final String pageNum;

  PerformTrendsEvent({required this.pageNum});
}



