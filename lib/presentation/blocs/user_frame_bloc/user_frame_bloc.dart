import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/frame_model.dart';
import 'package:tvk_poster/data/repositories/home_repo.dart';

part 'user_frame_event.dart';
part 'user_frame_state.dart';

class UserFrameBloc extends Bloc<UserFrameEvent, UserFrameState> {
  UserFrameBloc() : super(UserFrameInitial()) {
    on<FetchUserFramesEvent>(performUserFrameEvent);
    on<SelectFrameEvent>(selectFrameEvent);
  }

  FutureOr<void> performUserFrameEvent(
    FetchUserFramesEvent event,
    Emitter<UserFrameState> emit,
  ) async {
    print('Loading..✅');
    emit(UserFrameLoading());
    try {
      final frameData = await HomeRepo().getFrameData();

      print('Loaded frames: ${frameData.length}');
      emit(UserFrameSuccess(frameData: frameData, selectedFrameIndex: 0));
      print('Loading...✅');
    } catch (e) {
      print('Error while getting the frame data: $e');
      emit(UserFrameFailure());
    }
  }

  FutureOr<void> selectFrameEvent(
    SelectFrameEvent event,
    Emitter<UserFrameState> emit,
  ) {
    final currentState = state;
    if (currentState is UserFrameSuccess) {
      emit(currentState.copyWith(selectedFrameIndex: event.selectedFrameIndex));
    }
  }
}
