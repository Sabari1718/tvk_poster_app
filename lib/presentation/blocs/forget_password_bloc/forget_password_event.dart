part of 'forget_password_bloc.dart';

@immutable
sealed class ForgetPasswordEvent {}

final class SubmitForgetPasswordBtnEvent extends ForgetPasswordEvent {
  final String mobileNo;
  final String newPassword;

  SubmitForgetPasswordBtnEvent({
    required this.mobileNo,
    required this.newPassword,
  });
}
