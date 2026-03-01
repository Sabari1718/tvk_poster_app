part of 'subscription_bloc.dart';

@immutable
sealed class SubscriptionState {}

final class SubscriptionInitial extends SubscriptionState {}

final class SubscriptionDataLoading extends SubscriptionState {}

final class SubscriptionDataSuccess extends SubscriptionState {
  final SubscriptionResponse subscripData;
 final int? selectedPlanId;
  SubscriptionDataSuccess({required this.subscripData , this.selectedPlanId});
}

final class SubscriptionDataFailure extends SubscriptionState {}
