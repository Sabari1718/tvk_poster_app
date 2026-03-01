import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'frame_check_state.dart';

class FrameCheckCubit extends Cubit<int?> {
  FrameCheckCubit() : super(null);

  void selectFrame(int index) => emit(index);
}
