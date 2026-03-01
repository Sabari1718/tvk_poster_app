import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';

part 'edit_profile_event.dart';
part 'edit_profile_state.dart';

class EditProfileBloc extends Bloc<EditProfileEvent, EditProfileState> {
  final AccountRepo accountRepo = AccountRepo();

  EditProfileBloc() : super(EditProfileInitial()) {
    on<EditProfileBtnClickEvent>(editProfileBtnClickEvent);
  }

  FutureOr<void> editProfileBtnClickEvent(
      EditProfileBtnClickEvent event,
      Emitter<EditProfileState> emit,
      ) async {
    emit(EditProfileLoading());
    try {
      await accountRepo.editProfile(
        name: event.name,
        number: event.number,
        profilePic: event.profilePic,
      );
      emit(EditProfileSuccess());
    } catch (e) {
      print('Error in Bloc: $e');
      emit(EditProfileFailure());
    }
  }
}
