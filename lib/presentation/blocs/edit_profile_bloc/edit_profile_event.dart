part of 'edit_profile_bloc.dart';

@immutable
sealed class EditProfileEvent {}


final class EditProfileBtnClickEvent extends EditProfileEvent {
  final String name;
  final String number;
  final File? profilePic;

  EditProfileBtnClickEvent({
    required this.name,
    required this.number,
    this.profilePic,
  });
}

