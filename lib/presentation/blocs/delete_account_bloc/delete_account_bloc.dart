import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';

part 'delete_account_event.dart';
part 'delete_account_state.dart';

class DeleteAccountBloc extends Bloc<DeleteAccountEvent, DeleteAccountState> {
  DeleteAccountBloc() : super(DeleteAccountInitial()) {
    on<ClickDeleteAccountBloc>(clickDeleteAccountBloc);
  }

  FutureOr<void> clickDeleteAccountBloc(
    ClickDeleteAccountBloc event,
    Emitter<DeleteAccountState> emit,
  ) async {
    emit(DeleteAccountLoading());
    try {
      final response = await AccountRepo().deleteAccount();
      emit(DeleteAccountSuccess(message: response));
    } catch (e) {
      print('Error : $e');
      emit(DeleteAccountFailure(error: 'Somethink went wrong'));
    }
  }
}
