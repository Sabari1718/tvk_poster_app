import 'dart:async';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/local_storage/local_storage_service.dart';
import 'package:meta/meta.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tvk_poster/core/service/poster_generator_service.dart';
import 'package:tvk_poster/data/models/account_model.dart';
import 'package:tvk_poster/data/models/home_model.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';

part 'my_account_event.dart';
part 'my_account_state.dart';

class MyAccountBloc extends Bloc<MyAccountEvent, MyAccountState> {
  MyAccountBloc() : super(MyAccountInitial()) {
    on<PerformMyAccountEvent>(performMyAccountEvent);
    on<LogoutBlotusressed>(logoutBlotusressed);
  }
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  FutureOr<void> performMyAccountEvent(
      PerformMyAccountEvent event,
      Emitter<MyAccountState> emit,
      ) async {
    emit(MyAccountLoading());
    try {
      String? authValue = await secureStorage.read(key: 'auth_token');

      if (authValue == null) {
        emit(MyAccountNoAccess());
        return;
      }
      final AccountModel initialData = await AccountRepo().getAccountData();
      if (event.isFrameGenerate) {
        await FrameGeneratorService.generateAndUploadBulkFrames(
          name: event.name ?? initialData.data.name,
          phone: event.title2 ?? initialData.data.description,
          address: event.title3 ?? initialData.data.district,
          profilePicBytes: event.profilePicBytes,
          profilePicUrl: event.profilePicBytes == null ? initialData.data.photo : null,
          backgroundFrame: initialData.backgroundFrame,
        );

        // Manually update the model for immediate persistence in UI
        final AccountModel updatedModel = AccountModel(
          status: initialData.status,
          backgroundFrame: initialData.backgroundFrame,
          data: UserData(
            id: initialData.data.id,
            name: event.name ?? initialData.data.name,
            email: initialData.data.email,
            countryCode: initialData.data.countryCode,
            mlaId: initialData.data.mlaId,
            mobile: event.title2 ?? initialData.data.mobile,
            otpCode: initialData.data.otpCode,
            photo: initialData.data.photo, // generator service handles upload, url might be same or updated later
            subcriptionId: initialData.data.subcriptionId,
            paymentId: initialData.data.paymentId,
            description: event.title2 ?? initialData.data.description,
            district: event.title3 ?? initialData.data.district,
            registerAt: initialData.data.registerAt,
            paymentStatus: initialData.data.paymentStatus,
            verifyStatus: initialData.data.verifyStatus,
            status: initialData.data.status,
            deviceId: initialData.data.deviceId,
            createdAt: initialData.data.createdAt,
            updatedAt: DateTime.now().toString(),
            leadName: initialData.data.leadName,
            p1Address: event.title3 ?? initialData.data.p1Address,
          ),
        );
        emit(MyAccountSuccess(accountData: updatedModel));
      } else {
        emit(MyAccountSuccess(accountData: initialData));
      }
    } catch (e) {
      print('Error in the account bloc: $e');
      emit(MyAccountFailure());
    }
  }

  FutureOr<void> logoutBlotusressed(
      LogoutBlotusressed event,
      Emitter<MyAccountState> emit,
      ) async {
    final FlutterSecureStorage secureStorage = FlutterSecureStorage();
    final prefs = await SharedPreferences.getInstance();
    emit(MyAccountLoading());
    try {
      await secureStorage.deleteAll();
      await prefs.clear();
      await LocalStorageService().clearGeneratedFrames();

      emit(LogoutSuccess());
    } catch (e) {
      emit(LogoutFailure());
    }
  }
}
