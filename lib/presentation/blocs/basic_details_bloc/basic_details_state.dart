part of 'basic_details_bloc.dart';

@immutable
sealed class BasicDetailsState {}

final class BasicDetailsInitial extends BasicDetailsState {}

final class BasicDetailsLoading extends BasicDetailsState {}

final class BasicDetailsSuccess extends BasicDetailsState {
  final AppBasicDetails appBasicDetails;

  BasicDetailsSuccess({required this.appBasicDetails});

}

final class BasicDetailsFailure extends BasicDetailsState {}
