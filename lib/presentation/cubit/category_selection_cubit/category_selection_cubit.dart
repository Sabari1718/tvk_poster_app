import 'package:flutter_bloc/flutter_bloc.dart';

class CategorySelectionCubit extends Cubit<int?> {
  CategorySelectionCubit() : super(null); // default selected index is 0 (first)

  void selectCategory(int index) {
    emit(index);
  }
}
