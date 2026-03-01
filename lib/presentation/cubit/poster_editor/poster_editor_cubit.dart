import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';

class PosterEditorCubit extends Cubit<Uint8List?> {
  PosterEditorCubit() : super(null);

  void setEditedImage(Uint8List bytes) {
    emit(bytes);
  }

  void clearImage() {
    emit(null);
  }
}
