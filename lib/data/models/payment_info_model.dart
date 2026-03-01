class PaymentInfoResponse {
  final int status;
  final PaymentResponse response;

  PaymentInfoResponse({
    required this.status,
    required this.response,
  });

  factory PaymentInfoResponse.fromJson(Map<String, dynamic> json) {
    return PaymentInfoResponse(
      status: json['status'] ?? 0,
      response: PaymentResponse.fromJson(json['response']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'response': response.toJson(),
    };
  }
}

class PaymentResponse {
  final PaymentInfo paymentInfo;

  PaymentResponse({
    required this.paymentInfo,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      paymentInfo: PaymentInfo.fromJson(json['payment_info']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'payment_info': paymentInfo.toJson(),
    };
  }
}

class PaymentInfo {
  final String paymentBank;
  final String paymentAccountNo;
  final String paymentAccountName;
  final String accountIfsc;
  final String paymentBranch;
  final String paymentPhonepe;
  final String paymentUpiid;
  final String paymentPhoto;
  final String messageText;

  PaymentInfo({
    required this.paymentBank,
    required this.paymentAccountNo,
    required this.paymentAccountName,
    required this.accountIfsc,
    required this.paymentBranch,
    required this.paymentPhonepe,
    required this.paymentUpiid,
    required this.paymentPhoto,
    required this.messageText,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      paymentBank: json['payment_bank'] ?? '',
      paymentAccountNo: json['payment_account_no'] ?? '',
      paymentAccountName: json['payment_account_name'] ?? '',
      accountIfsc: json['account_ifsc'] ?? '',
      paymentBranch: json['payment_branch'] ?? '',
      paymentPhonepe: json['payment_phonepe'] ?? '',
      paymentUpiid: json['payment_upiid'] ?? '',
      paymentPhoto: json['payment_photo'] ?? '',
      messageText: json['message_text'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'payment_bank': paymentBank,
      'payment_account_no': paymentAccountNo,
      'payment_account_name': paymentAccountName,
      'account_ifsc': accountIfsc,
      'payment_branch': paymentBranch,
      'payment_phonepe': paymentPhonepe,
      'payment_upiid': paymentUpiid,
      'payment_photo': paymentPhoto,
      'message_text': messageText,
    };
  }
}
