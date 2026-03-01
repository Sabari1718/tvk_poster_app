part of 'my_account_bloc.dart';

@immutable
sealed class MyAccountEvent {}

final class PerformMyAccountEvent extends MyAccountEvent {
  final bool isFrameGenerate;
  String? name;
  String? title2;
  String? title3;
  Uint8List? profilePicBytes;
  PerformMyAccountEvent({
    required this.isFrameGenerate,
    this.name,
    this.profilePicBytes,
    this.title2,
    this.title3,
  });
}

final class LogoutBlotusressed extends MyAccountEvent {}
