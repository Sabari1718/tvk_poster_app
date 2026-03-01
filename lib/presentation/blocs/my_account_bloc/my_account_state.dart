part of 'my_account_bloc.dart';

@immutable
sealed class MyAccountState {}

final class MyAccountInitial extends MyAccountState {}

final class MyAccountLoading extends MyAccountState {}

final class MyAccountSuccess extends MyAccountState {
  final AccountModel accountData;

  MyAccountSuccess({required this.accountData});

  ProfileInfo get profileInfo => ProfileInfo(
    name: accountData.data.name,
    mobile: accountData.data.mobile,
    photo: accountData.data.photo,
    paymentStatus: accountData.data.paymentStatus,
    address: accountData.data.p1Address,
  );
}

final class MyAccountFailure extends MyAccountState {}


final class MyAccountNoAccess extends MyAccountState {}


final class LogoutLoading extends MyAccountState {}


final class LogoutSuccess extends MyAccountState {}

final class LogoutFailure extends MyAccountState {}


