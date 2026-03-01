import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/payment_info_model.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';

part 'offline_payment_event.dart';
part 'offline_payment_state.dart';

class OfflinePaymentBloc
    extends Bloc<OfflinePaymentEvent, OfflinePaymentState> {
  OfflinePaymentBloc() : super(OfflinePaymentInitial()) {
    on<PerformOfflinePaymentEvent>(performOfflinePaymentEvent);
    on<PickReceiptEvent>(_onPickReceiptEvent);
    on<UploadReceiptEvent>(_onUploadReceiptEvent);
  }

  FutureOr<void> performOfflinePaymentEvent(
      PerformOfflinePaymentEvent event,
      Emitter<OfflinePaymentState> emit,
      ) async {
    emit(OfflinePaymentLoading());
    try {
      final response = await AccountRepo().getOffilePaymentData();
      emit(OfflinePaymentSuccess(paymentInfoData: response));
    } catch (e) {
      print('Error in bloc : $e');
      emit(OfflinePaymentFailure());
    }
  }

  FutureOr<void> _onPickReceiptEvent(
      PickReceiptEvent event,
      Emitter<OfflinePaymentState> emit,
      ) {
    if (state is OfflinePaymentSuccess) {
      final currentState = state as OfflinePaymentSuccess;
      emit(currentState.copyWith(selectedImage: event.image, uploadSuccess: null));
    }
  }

  FutureOr<void> _onUploadReceiptEvent(
      UploadReceiptEvent event,
      Emitter<OfflinePaymentState> emit,
      ) async {
    if (state is OfflinePaymentSuccess) {
      final currentState = state as OfflinePaymentSuccess;
      if (currentState.selectedImage == null) return;

      emit(currentState.copyWith(isUploading: true, uploadSuccess: null));

      try {
        await AccountRepo().uploadPaymentReceipt(
          receiptFile: currentState.selectedImage!,
        );
        emit(currentState.copyWith(isUploading: false, uploadSuccess: true));
      } catch (e) {
        emit(currentState.copyWith(isUploading: false, uploadSuccess: false));
      }
    }
  }
}
