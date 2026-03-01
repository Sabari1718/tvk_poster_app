import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/today_poster_response.dart';
import 'package:tvk_poster/data/repositories/home_repo.dart';

part 'view_all_event.dart';
part 'view_all_state.dart';

class ViewAllBloc extends Bloc<ViewAllEvent, ViewAllState> {
  final HomeRepo homeRepo;

  ViewAllBloc(this.homeRepo) : super(ViewAllInitial()) {
    on<FetchTodayPostersEvent>(_onFetchTodayPosters);
    on<FetchFeedPostersEvent>(_onFetchFeedPosters);
  }

  // ================= TODAY =================

  Future<void> _onFetchTodayPosters(
      FetchTodayPostersEvent event,
      Emitter<ViewAllState> emit,
      ) async {
    emit(TodayPosterLoading());

    try {
      final response = await homeRepo.getTodayPosters();

      emit(
        TodayPosterSuccess(
          todayPosters: response.todayPosters,
        ),
      );
    } catch (e) {
      emit(TodayPosterFailure(message: e.toString()));
    }
  }

  // ================= FEED =================

  Future<void> _onFetchFeedPosters(
      FetchFeedPostersEvent event,
      Emitter<ViewAllState> emit,
      ) async {
    emit(FeedPosterLoading());

    try {
      final response = await homeRepo.getFeedPosters();

      // 🔥 VERY IMPORTANT FIX
      // Feed also returning same model structure
      emit(
        FeedPosterSuccess(
          feedPosters: response.todayPosters,
        ),
      );
    } catch (e) {
      emit(FeedPosterFailure(message: e.toString()));
    }
  }
}