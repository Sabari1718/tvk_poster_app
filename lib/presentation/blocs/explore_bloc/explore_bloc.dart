import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/feed_poster_response_model.dart';
import 'package:tvk_poster/data/repositories/explore_repo.dart';

part 'explore_event.dart';
part 'explore_state.dart';

class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  ExploreBloc() : super(BusinessInitial()) {
    on<PerformBusinessEvent>(performBusinessEvent);
  }

  FutureOr<void> performBusinessEvent(
      PerformBusinessEvent event,
      Emitter<ExploreState> emit,
      ) async {
    emit(ExploreDataLoading());
    try {
      final data = await ExploreRepo().getExploreData();
      emit(ExploreDataSuccess(data: data));
    } catch (e) {
      print('Error while getting an data in bloc : $e');
      emit(ExploreDataFailure());
    }
  }
}
