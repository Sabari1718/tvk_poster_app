import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/presentation/cubit/payment_cubit/payment_cubit_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit() : super(const PaymentState());

  void selectImage(File image) {
    emit(state.copyWith(selectedImage: image));
  }

  void clearImage() {
    emit(state.copyWith(selectedImage: null));
  }
}
