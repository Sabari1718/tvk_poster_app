part of 'payment_info_bloc.dart';

@immutable
sealed class PaymentInfoEvent {}


final class FetchPaymentInfo extends PaymentInfoEvent {}

