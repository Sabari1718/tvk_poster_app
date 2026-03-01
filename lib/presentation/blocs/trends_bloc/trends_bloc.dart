import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/trends_model.dart';
import 'package:tvk_poster/data/repositories/trends_repo.dart';

part 'trends_event.dart';
part 'trends_state.dart';

class TrendsBloc extends Bloc<TrendsEvent, TrendsState> {
  final TrendsRepo _repo = TrendsRepo();

  TrendsBloc() : super(TrendsInitial()) {
    on<PerformTrendsEvent>(_performTrendsEvent);
  }

  Future<void> _performTrendsEvent(
    PerformTrendsEvent event,
    Emitter<TrendsState> emit,
  ) async {
    try {
      final currentState = state;

      // 🔹 INITIAL LOAD
      if (currentState is! TrendsDataSuccess) {
        if (state is TrendsDataLoading) {
          return; // Already loading initial data
        }
        emit(TrendsDataLoading());

        final response = await _repo.getMyPostData(event.pageNum);
        emit(TrendsDataSuccess(trendsData: response));
        return;
      }

      // 🔹 PAGINATION
      if (currentState.isLoadingMore || currentState.hasReachedMax) {
        return;
      }

      emit(currentState.copyWith(isLoadingMore: true));

      final response = await _repo.getMyPostData(event.pageNum);

      // Capture the state again after the async gap
      final updatedState = state;
      if (updatedState is! TrendsDataSuccess) return;

      final newList = response.response.requestData.data;

      if (newList.isEmpty) {
        emit(updatedState.copyWith(isLoadingMore: false, hasReachedMax: true));
      } else {
        final oldList = updatedState.trendsData.response.requestData.data;

        // Prevent duplicates by checking poster_id
        final existingIds = oldList.map((item) => item.posterId).toSet();
        final uniqueNewList =
            newList.where((item) => !existingIds.contains(item.posterId)).toList();

        if (uniqueNewList.isEmpty) {
          emit(updatedState.copyWith(isLoadingMore: false));
          return;
        }

        emit(
          TrendsDataSuccess(
            trendsData: updatedState.trendsData.copyWith(
              response: updatedState.trendsData.response.copyWith(
                requestData: updatedState.trendsData.response.requestData
                    .copyWith(data: [...oldList, ...uniqueNewList]),
              ),
            ),
          ),
        );
      }
    } catch (e) {
      emit(TrendsDataFailure());
    }
  }
}
