import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/home_model.dart';
import 'package:tvk_poster/data/repositories/home_repo.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitial()) {
    on<PerformHomeEvent>(performHomeEvent);
  }

  /// Builds the exact error message from exception (Dio or any).
  String _getExactErrorMessage(dynamic e) {
    if (e is DioException) {
      final msg = e.message ?? e.type.name;
      final response = e.response;
      if (response?.data != null) {
        final data = response!.data;
        if (data is Map && data['message'] != null) {
          return data['message'].toString();
        }
        if (data is Map && data['error'] != null) {
          return data['error'].toString();
        }
        return '$msg\n${data.toString()}';
      }
      return msg;
    }
    return e.toString();
  }

  FutureOr<void> performHomeEvent(
      PerformHomeEvent event,
      Emitter<HomeState> emit,
      ) async {
    emit(HomeLoading());
    try {
      final homeApiData = await HomeRepo().getHomeData();
      if (homeApiData == null) {
        emit(HomeFailure(
          error: 'Unable to load. Please check your connection and try again.',
        ));
        return;
      }
      emit(HomeSuccess(homeData: homeApiData));
    } catch (e, stackTrace) {
      print('Error in home bloc: $e');
      print(stackTrace);
      final String exactError = _getExactErrorMessage(e);
      emit(HomeFailure(error: exactError));
    }
  }
}
