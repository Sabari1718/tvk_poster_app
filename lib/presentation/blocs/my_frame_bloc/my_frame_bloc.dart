import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/my_frame_model.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';

part 'my_frame_event.dart';
part 'my_frame_state.dart';

class MyFrameBloc extends Bloc<MyFrameEvent, MyFrameState> {
  MyFrameBloc() : super(MyFrameInitial()) {
    on<PerformMyFrameEvent>(performMyFrameEvent);
  }

  FutureOr<void> performMyFrameEvent(
      PerformMyFrameEvent event,
      Emitter<MyFrameState> emit,
      ) async {
    emit(MyFrameLoading());
    try {
      final response = await AccountRepo().getMyFrameData();
      emit(MyFrameSuccess(myFrame: response));
    } catch (e) {
      emit(MyFrameFailure());
    }
  }
}
