class SubscriptionResponse {
  final int status;
  final SubscriptionData response;

  SubscriptionResponse({
    required this.status,
    required this.response,
  });

  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionResponse(
      status: json['status'],
      response: SubscriptionData.fromJson(json['response']),
    );
  }
}

class SubscriptionData {
  final String title;
  final List<SubscriptionPlan> subscriptions;
  final Map<String, String> planDetails;

  SubscriptionData({
    required this.title,
    required this.subscriptions,
    required this.planDetails,
  });

  factory SubscriptionData.fromJson(Map<String, dynamic> json) {
    return SubscriptionData(
      title: json['title'],
      subscriptions: (json['subscriptions'] as List)
          .map((e) => SubscriptionPlan.fromJson(e))
          .toList(),
      planDetails:
          (json['plan_details'] as Map<String, dynamic>).map((key, value) {
        return MapEntry(key, value.toString());
      }),
    );
  }
}

class SubscriptionPlan {
  final String subcriptionName;
  final int subcriptionId;
  final String slug;
  final String price;
  final List<String> description;
  final String totalDays;

  SubscriptionPlan({
    required this.subcriptionName,
    required this.subcriptionId,
    required this.slug,
    required this.price,
    required this.description,
    required this.totalDays,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      subcriptionName: json['subcription_name'],
      subcriptionId: json['subcription_id'],
      slug: json['slug'],
      price: json['price'],
      description: List<String>.from(json['description']),
      totalDays: json['total_days'],
    );
  }
}
