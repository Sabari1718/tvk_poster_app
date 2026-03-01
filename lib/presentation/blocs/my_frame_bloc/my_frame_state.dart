part of 'my_frame_bloc.dart';

@immutable
sealed class MyFrameState {}

final class MyFrameInitial extends MyFrameState {}

final class MyFrameLoading extends MyFrameState {}

final class MyFrameSuccess extends MyFrameState {
  final FrameResponseModel myFrame;

  MyFrameSuccess({required this.myFrame});

}

final class MyFrameFailure extends MyFrameState {}

