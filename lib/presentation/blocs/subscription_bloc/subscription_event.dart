part of 'subscription_bloc.dart';

@immutable
sealed class SubscriptionEvent {}

final class PerformSubscriptionEvent extends SubscriptionEvent {}

class SelectSubscriptionPlanEvent extends SubscriptionEvent {
  final int? planId;
  SelectSubscriptionPlanEvent(this.planId);
}
