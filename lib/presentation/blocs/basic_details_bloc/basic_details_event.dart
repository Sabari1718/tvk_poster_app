part of 'basic_details_bloc.dart';

@immutable
sealed class BasicDetailsEvent {}

final class PerformBasicDetailsEvent extends BasicDetailsEvent {
  final String localeCode;
  PerformBasicDetailsEvent({required this.localeCode});
}
