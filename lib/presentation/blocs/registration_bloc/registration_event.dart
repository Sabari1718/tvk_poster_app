part of 'registration_bloc.dart';

@immutable
sealed class RegistrationEvent {}


final class SubmitRegistrationEvent extends RegistrationEvent {
  final RegistrationModel model;

  SubmitRegistrationEvent({required this.model});

}

