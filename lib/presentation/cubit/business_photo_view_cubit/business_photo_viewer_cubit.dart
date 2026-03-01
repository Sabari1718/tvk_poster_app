import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'business_photo_viewer_state.dart';

class BusinessPhotoViewerCubit extends Cubit<int> {
  BusinessPhotoViewerCubit() : super(0);

  void onPageChanged(int index) => emit(index);
}
