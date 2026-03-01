import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/repositories/auth_api.dart';

part 'forget_password_event.dart';
part 'forget_password_state.dart';

class ForgetPasswordBloc
    extends Bloc<ForgetPasswordEvent, ForgetPasswordState> {
  ForgetPasswordBloc() : super(ForgetPasswordInitial()) {
    on<SubmitForgetPasswordBtnEvent>(submitForgetPasswordBtnEvent);
  }

  Future<void> submitForgetPasswordBtnEvent(
      SubmitForgetPasswordBtnEvent event,
      Emitter<ForgetPasswordState> emit,
      ) async {
    emit(ForgetPasswordLoading());
    try {
      final response = await AuthApi().forgetPassword(
        mobileNo: event.mobileNo,
        newPassword: event.newPassword,
      );

      if (response != null && response['status'] == 1) {
        emit(
          ForgetPasswordSuccess(
            message: response['message'] ?? 'Password updated successfully',
          ),
        );
      } else {
        // Ensure response contains a message in case of failure
        emit(
          ForgetPasswordFailure(
            error: response?['message'] ?? 'Unknown error occurred',
          ),
        );
      }
    } catch (e) {
      print('Error: $e');
      emit(
        ForgetPasswordFailure(error: 'Something went wrong, please try again.'),
      );
    }
  }
}
