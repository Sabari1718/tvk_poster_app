import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/models/payment_details_model.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';

part 'payment_info_event.dart';
part 'payment_info_state.dart';

class PaymentInfoBloc extends Bloc<PaymentInfoEvent, PaymentInfoState> {
  PaymentInfoBloc() : super(PaymentInfoInitial()) {
    on<FetchPaymentInfo>(_onFetchPaymentInfo);
  }

  Future<void> _onFetchPaymentInfo(
      FetchPaymentInfo event,
      Emitter<PaymentInfoState> emit,
      ) async {
    emit(PaymentInfoLoading());

    try {
      final PaymentDetailsResponse paymentDetails = await AccountRepo()
          .getPaymentDetails();
      emit(
        PaymentInfoLoaded(
          paymentDetails: paymentDetails.response.paymentDetails,
        ),
      );
    } catch (e) {
      emit(PaymentInfoError(message: e.toString()));
    }
  }
}
