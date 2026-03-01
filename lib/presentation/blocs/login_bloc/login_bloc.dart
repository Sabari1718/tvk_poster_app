import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/repositories/auth_api.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitial()) {
    on<LoginBlotusressed>(loginBlotusressed);
  }

  FutureOr<void> loginBlotusressed(
      LoginBlotusressed event,
      Emitter<LoginState> emit,
      ) async {
    emit(LoginLoading());
    try {
      final response = await AuthApi().authenticate(
        event.number,
        event.password,
      );

      if (response['status'] == 1) {
        emit(LoginSuccess());
      } else {
        emit(LoginFailure(error: response['message']));
      }
    } catch (e) {
      print('Error in bloc : $e');
      emit(LoginFailure(error: e.toString()));
    }
  }
}
