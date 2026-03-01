import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/home_model.dart';
import 'package:tvk_poster/data/repositories/home_repo.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitial()) {
    on<PerformHomeEvent>(performHomeEvent);
  }

  FutureOr<void> performHomeEvent(
      PerformHomeEvent event,
      Emitter<HomeState> emit,
      ) async {
    emit(HomeLoading());
    try {
      final homeApiData = await HomeRepo().getHomeData();
      emit(HomeSuccess(homeData: homeApiData));
    } catch (e) {
      print('erro in bloc : $e');
      emit(HomeFailure(error: e.toString()));
    }
  }
}
