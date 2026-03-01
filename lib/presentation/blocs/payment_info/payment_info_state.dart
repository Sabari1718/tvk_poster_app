part of 'payment_info_bloc.dart';

@immutable
sealed class PaymentInfoState {}

final class PaymentInfoInitial extends PaymentInfoState {}

final class PaymentInfoLoading extends PaymentInfoState {}

final class PaymentInfoLoaded extends PaymentInfoState {
  final PaymentDetails paymentDetails;

  PaymentInfoLoaded({required this.paymentDetails});
}

final class PaymentInfoError extends PaymentInfoState {
  final String message;

  PaymentInfoError({required this.message});
}
