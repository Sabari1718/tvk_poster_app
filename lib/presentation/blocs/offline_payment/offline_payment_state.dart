part of 'offline_payment_bloc.dart';


@immutable
sealed class OfflinePaymentState {}

final class OfflinePaymentInitial extends OfflinePaymentState {}

final class OfflinePaymentLoading extends OfflinePaymentState {}

final class OfflinePaymentSuccess extends OfflinePaymentState {
  final PaymentInfoResponse paymentInfoData;
  final File? selectedImage;
  final bool isUploading;
  final bool? uploadSuccess;

  OfflinePaymentSuccess({
    required this.paymentInfoData,
    this.selectedImage,
    this.isUploading = false,
    this.uploadSuccess,
  });

  OfflinePaymentSuccess copyWith({
    PaymentInfoResponse? paymentInfoData,
    File? selectedImage,
    bool? isUploading,
    bool? uploadSuccess,
  }) {
    return OfflinePaymentSuccess(
      paymentInfoData: paymentInfoData ?? this.paymentInfoData,
      selectedImage: selectedImage ?? this.selectedImage,
      isUploading: isUploading ?? this.isUploading,
      uploadSuccess: uploadSuccess ?? this.uploadSuccess,
    );
  }
}

final class OfflinePaymentFailure extends OfflinePaymentState {}
