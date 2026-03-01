import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/register_model.dart';
import 'package:tvk_poster/data/repositories/auth_api.dart';

part 'registration_event.dart';
part 'registration_state.dart';

class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  RegistrationBloc() : super(RegistrationInitial()) {
    on<SubmitRegistrationEvent>(_submitRegistration);
  }

  FutureOr<void> _submitRegistration(
    SubmitRegistrationEvent event,
    Emitter<RegistrationState> emit,
  ) async {
    try {
      emit(RegistrationLoading());
      final response = await AuthApi().registeration(event.model);
      if (response['status'] == 1) {
        emit(RegistrationSuccess(response['message']));
      } else {
        emit(RegistrationFailure(response['message']));
      }
    } catch (e) {
      emit(
        RegistrationFailure(
          'Somethink went wrong. please contact support team',
        ),
      );
    }
  }
}
