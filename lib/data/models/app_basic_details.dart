class AppBasicDetails {
  final int status;
  final AppConfigResponse response;

  AppBasicDetails({required this.status, required this.response});

  factory AppBasicDetails.fromJson(Map<String, dynamic> json) {
    return AppBasicDetails(
      status: json['status'] ?? 0,
      response: AppConfigResponse.fromJson(json['response'] ?? {}),
    );
  }
}

class AppConfigResponse {
  final String mithraDemoUrl;
  final String contactMobile;

  final String contactEmail;
  final String contactAddress;
  final String basicFrame;
  final String authorization;
  final String thondanQrCodeDesign;
  final String currencyCode;
  final String whatsappNo;

  final List<KeyValueModel> purpose;
  final List<KeyValueModel> mlaList;
  final List<KeyValueModel> districtArr;
  final List<KeyValueModel> paymentArr;

  AppConfigResponse({
    required this.mithraDemoUrl,
    required this.contactMobile,
    required this.contactEmail,
    required this.contactAddress,
    required this.basicFrame,
    required this.thondanQrCodeDesign,
    required this.authorization,
    required this.currencyCode,
    required this.whatsappNo,
    required this.purpose,
    required this.mlaList,
    required this.districtArr,
    required this.paymentArr,
  });

  factory AppConfigResponse.fromJson(Map<String, dynamic> json) {
    return AppConfigResponse(
      mithraDemoUrl: json['mithra_demo_url']?.toString() ?? '',
      authorization: json['Authorization']?.toString() ?? '',
      contactMobile: json['contact_mobile']?.toString() ?? '',
      contactAddress: json['contact_email']?.toString() ?? '',
      contactEmail: json['contact_address']?.toString() ?? '',
      basicFrame: json['basic_frame']?.toString() ?? '',
      thondanQrCodeDesign: json['thondan_qr_code_design']?.toString() ?? '',
      currencyCode: json['currency_code']?.toString() ?? '',
      whatsappNo: json['whatsapp_no']?.toString() ?? '',
      purpose: (json['purpose'] as List<dynamic>? ?? [])
          .map((e) => KeyValueModel.fromJson(e))
          .toList(),
      mlaList: (json['mla_list'] as List<dynamic>? ?? [])
          .map((e) => KeyValueModel.fromJson(e))
          .toList(),
      districtArr: (json['district_arr'] as List<dynamic>? ?? [])
          .map((e) => KeyValueModel.fromJson(e))
          .toList(),
      paymentArr: (json['payment_arr'] as List<dynamic>? ?? [])
          .map((e) => KeyValueModel.fromJson(e))
          .toList(),
    );
  }
}

class KeyValueModel {
  final String key;
  final String value;

  KeyValueModel({required this.key, required this.value});

  factory KeyValueModel.fromJson(Map<String, dynamic> json) {
    return KeyValueModel(
      key: json['key']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }
}
