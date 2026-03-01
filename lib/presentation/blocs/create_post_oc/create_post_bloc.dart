import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
// import 'package:photo_manager/photo_manager.dart';

part 'create_post_event.dart';
part 'create_post_state.dart';

class CreatePostBloc extends Bloc<CreatePostEvent, CreatePostState> {
  CreatePostBloc() : super(CreatePostInitial()) {
    on<LoadAssetsData>(loadAssetsData);
  }

  FutureOr<void> loadAssetsData(
      LoadAssetsData event,
      Emitter<CreatePostState> emit,
      ) async {
    // PhotoManager logic removed to comply with policy.
    // The UI now uses a system picker.
    emit(PostLoadedSuccessState());
  }
}
