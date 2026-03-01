import 'dart:io';

class PaymentState {
  final File? selectedImage;

  const PaymentState({this.selectedImage});

  PaymentState copyWith({File? selectedImage}) {
    return PaymentState(selectedImage: selectedImage ?? this.selectedImage);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentState &&
          runtimeType == other.runtimeType &&
          selectedImage?.path == other.selectedImage?.path;

  @override
  int get hashCode => selectedImage?.path.hashCode ?? 0;
}