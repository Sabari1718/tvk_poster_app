part of 'user_frame_bloc.dart';

@immutable
sealed class UserFrameEvent {}

class FetchUserFramesEvent extends UserFrameEvent {}

final class SelectFrameEvent extends UserFrameEvent {
  final int? selectedFrameIndex;

  SelectFrameEvent(this.selectedFrameIndex);
}
