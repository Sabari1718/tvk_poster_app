import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/subscription_model.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';

part 'subscription_event.dart';
part 'subscription_state.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  SubscriptionBloc() : super(SubscriptionInitial()) {
    on<PerformSubscriptionEvent>(performSubscriptionEvent);
    on<SelectSubscriptionPlanEvent>(selectSubscriptionPlanEvent);
  }

  FutureOr<void> performSubscriptionEvent(
    PerformSubscriptionEvent event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionDataLoading());
    try {
      final response = await AccountRepo().getSubscriptionData();
      final firstPlanId = 3;
      emit(SubscriptionDataSuccess(subscripData: response , selectedPlanId: firstPlanId));
    } catch (e) {
      print('Error while getting the data from api in bloc : $e');
      emit(SubscriptionDataFailure());
    }
  }

  FutureOr<void> selectSubscriptionPlanEvent(
    SelectSubscriptionPlanEvent event,
    Emitter<SubscriptionState> emit,
  ) {
    if (state is SubscriptionDataSuccess) {
      final current = state as SubscriptionDataSuccess;
      emit(
        SubscriptionDataSuccess(
          subscripData: current.subscripData,
          selectedPlanId: event.planId,
        ),
      );
    }
  }
}
