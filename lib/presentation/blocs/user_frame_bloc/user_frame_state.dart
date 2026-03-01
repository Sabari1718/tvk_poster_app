part of 'user_frame_bloc.dart';

@immutable
sealed class UserFrameState {}

final class UserFrameInitial extends UserFrameState {}

final class UserFrameLoading extends UserFrameState {}

class UserFrameSuccess extends UserFrameState {
  final List<FrameModel> frameData;
  final int selectedFrameIndex;

  UserFrameSuccess({required this.frameData, required this.selectedFrameIndex});

  UserFrameSuccess copyWith({
    List<FrameModel>? frameData,
    int? selectedFrameIndex,
  }) {
    return UserFrameSuccess(
      frameData: frameData ?? this.frameData,
      selectedFrameIndex: selectedFrameIndex ?? this.selectedFrameIndex,
    );
  }
}

final class UserFrameFailure extends UserFrameState {}
