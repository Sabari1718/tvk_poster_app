part of 'delete_account_bloc.dart';

@immutable
sealed class DeleteAccountEvent {}

final class ClickDeleteAccountBloc extends DeleteAccountEvent {
  final String? reason;

  ClickDeleteAccountBloc({this.reason});
}
