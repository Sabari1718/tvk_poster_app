import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/core/local_storage/local_storage_service.dart';
import 'package:tvk_poster/data/models/app_basic_details.dart';
import 'package:tvk_poster/data/repositories/auth_api.dart';

part 'basic_details_event.dart';
part 'basic_details_state.dart';

class BasicDetailsBloc extends Bloc<BasicDetailsEvent, BasicDetailsState> {
  BasicDetailsBloc() : super(BasicDetailsInitial()) {
    on<PerformBasicDetailsEvent>(performBasicDetailsEvent);
  }

  FutureOr<void> performBasicDetailsEvent(
      PerformBasicDetailsEvent event,
      Emitter<BasicDetailsState> emit,
      ) async {
    emit(BasicDetailsLoading());

    try {
      // Try API first
      final response = await AuthApi().getBasicDetailsData(event.localeCode);

      if (response != null) {
        emit(BasicDetailsSuccess(appBasicDetails: response));
        return;
      }

      // If API returns null → fallback to local
      final localData = await LocalStorageService.getBasicDetails();

      if (localData != null) {
        emit(BasicDetailsSuccess(appBasicDetails: localData));
      } else {
        emit(BasicDetailsFailure());
      }
    } catch (e) {
      print("Error loading basic details: $e");

      // API failed → fallback to stored data
      final localData = await LocalStorageService.getBasicDetails();

      if (localData != null) {
        emit(BasicDetailsSuccess(appBasicDetails: localData));
      } else {
        emit(BasicDetailsFailure());
      }
    }
  }
}
