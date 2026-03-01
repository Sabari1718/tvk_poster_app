import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/category_poster_response_model.dart';
import 'package:tvk_poster/data/repositories/home_repo.dart';

part 'categories_posters_event.dart';
part 'categories_posters_state.dart';

class CategoriesPostersBloc
    extends Bloc<CategoriesPostersEvent, CategoriesPostersState> {
  CategoriesPostersBloc() : super(CategoriesPostersInitial()) {
    on<GetCategoryPosterEvent>(getCategoryPosterEvent);
  }

  FutureOr<void> getCategoryPosterEvent(
      GetCategoryPosterEvent event,
      Emitter<CategoriesPostersState> emit,
      ) async {
    try {
      final currentState = state;

      bool isNewCategoryOrFirstLoad =
          currentState is! CategoriesPostersSuccess || event.pageNum == '1';

      // If page 1 → treat as fresh load (either first time or category changed)
      if (isNewCategoryOrFirstLoad) {
        emit(CategoriesPostersLoading());

        final categoriesPosterData = await HomeRepo().getCategoriesPoster(
          categoryId: event.ctryId ?? '',
          pageNum: event.pageNum,
        );

        emit(
          CategoriesPostersSuccess(
            categoriesPosterData: categoriesPosterData,
            isLoadingMore: false,
            hasReachedMax:
            categoriesPosterData.response.catPosters.data.isEmpty,
          ),
        );
        return;
      }

      // Pagination (only when same category, page > 1)
      if (currentState is CategoriesPostersSuccess) {
        if (currentState.isLoadingMore || currentState.hasReachedMax) return;

        emit(currentState.copyWith(isLoadingMore: true));

        final categoriesPosterData = await HomeRepo().getCategoriesPoster(
          categoryId: event.ctryId ?? '',
          pageNum: event.pageNum,
        );

        final newPosters = categoriesPosterData.response.catPosters.data;

        if (newPosters.isEmpty) {
          emit(
            currentState.copyWith(isLoadingMore: false, hasReachedMax: true),
          );
        } else {
          final updatedData = currentState.categoriesPosterData.copyWith(
            response: currentState.categoriesPosterData.response.copyWith(
              catPosters: currentState.categoriesPosterData.response.catPosters
                  .copyWith(
                data: [
                  ...currentState
                      .categoriesPosterData
                      .response
                      .catPosters
                      .data,
                  ...newPosters,
                ],
              ),
            ),
          );

          emit(
            currentState.copyWith(
              categoriesPosterData: updatedData,
              isLoadingMore: false,
            ),
          );
        }
      }
    } catch (e) {
      print('Error: $e');
      emit(CategoriesPostersFailure());
    }
  }
}
