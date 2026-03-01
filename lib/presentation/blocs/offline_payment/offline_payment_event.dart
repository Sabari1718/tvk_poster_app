part of 'offline_payment_bloc.dart';


@immutable
sealed class OfflinePaymentEvent {}

final class PerformOfflinePaymentEvent extends OfflinePaymentEvent {}
final class PickReceiptEvent extends OfflinePaymentEvent {
  final File image;
  PickReceiptEvent({required this.image});
}

final class UploadReceiptEvent extends OfflinePaymentEvent {}
