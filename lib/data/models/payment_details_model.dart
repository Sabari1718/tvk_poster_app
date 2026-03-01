class PaymentDetailsResponse {
  final int status;
  final PaymentDetailsData response;

  PaymentDetailsResponse({
    required this.status,
    required this.response,
  });

  factory PaymentDetailsResponse.fromJson(Map<String, dynamic> json) {
    return PaymentDetailsResponse(
      status: json['status'] ?? 0,
      response: PaymentDetailsData.fromJson(json['response'] ?? {}),
    );
  }
}

class PaymentDetailsData {
  final PaymentDetails paymentDetails;

  PaymentDetailsData({required this.paymentDetails});

  factory PaymentDetailsData.fromJson(Map<String, dynamic> json) {
    return PaymentDetailsData(
      paymentDetails: PaymentDetails.fromJson(json['paymet_details'] ?? {}),
    );
  }
}

class PaymentDetails {
  final String planName;
  final List<String> description;
  final String amount;
  final String nextBillDate;

  PaymentDetails({
    required this.planName,
    required this.description,
    required this.amount,
    required this.nextBillDate,
  });

  factory PaymentDetails.fromJson(Map<String, dynamic> json) {
    return PaymentDetails(
      planName: json['plan_name'] ?? '',
      description: List<String>.from(json['description'] ?? []),
      amount: json['amount'] ?? '',
      nextBillDate: json['next_bill_date'] ?? '',
    );
  }
}
