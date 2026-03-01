import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'categories_view_event.dart';
part 'categories_view_state.dart';

class CategoriesViewBloc
    extends Bloc<CategoriesViewEvent, CategoriesViewState> {
  CategoriesViewBloc() : super(CategoriesViewInitial()) {
    on<PerformCategoriesViewEvent>(performCategoriesViewEvent);
  }

  FutureOr<void> performCategoriesViewEvent(
      PerformCategoriesViewEvent event,
      Emitter<CategoriesViewState> emit,
      ) {
    emit(CategoriesDataLoading());
    try {
      // API Call...
      emit(CategoriesDataSuccess());
    } catch (e) {
      print('Error : $e');
      emit(CategoriesDataFailure());
    }
  }
}
