import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
// import 'package:photo_manager/photo_manager.dart';

part 'create_post_preview_state.dart';

class CreatePostPreviewCubit extends Cubit<CreatePostPreviewState> {
  CreatePostPreviewCubit() : super(CreatePostPreviewInitial());

  void selectFile(File file) {
    emit(CreatePostPreviewSelected(file));
  }
}
