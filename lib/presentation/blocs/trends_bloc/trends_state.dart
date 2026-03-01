part of 'trends_bloc.dart';

@immutable
sealed class TrendsState {}

final class TrendsInitial extends TrendsState {}

final class TrendsDataLoading extends TrendsState {}

final class TrendsDataSuccess extends TrendsState {
  final MyPosterResponseModel trendsData;
  final bool isLoadingMore;
  final bool hasReachedMax;

  TrendsDataSuccess({
    required this.trendsData,
    this.isLoadingMore = false,
    this.hasReachedMax = false,
  });

  TrendsDataSuccess copyWith({
    MyPosterResponseModel? trendsData,
    bool? isLoadingMore,
    bool? hasReachedMax,
  }) {
    return TrendsDataSuccess(
      trendsData: trendsData ?? this.trendsData,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

final class TrendsDataFailure extends TrendsState {}
