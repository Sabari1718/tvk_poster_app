part of 'frame_check_cubit.dart';

@immutable
sealed class FrameCheckState {}

final class FrameCheckInitial extends FrameCheckState {}

final class FrameCheckSelected extends FrameCheckState {
  final int selectedIndex;

  FrameCheckSelected({required this.selectedIndex});

}
