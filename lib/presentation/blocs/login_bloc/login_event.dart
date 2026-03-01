part of 'login_bloc.dart';

@immutable
sealed class LoginEvent {}

final class LoginBlotusressed extends LoginEvent {
  final String number;
  final String password;

  LoginBlotusressed({required this.number, required this.password});
}
