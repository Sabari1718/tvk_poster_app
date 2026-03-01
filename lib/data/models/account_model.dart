class AccountModel {
  final int status;
  final UserData data;
  final List<BackgroundFrame> backgroundFrame;

  AccountModel({
    required this.status,
    required this.data,
    required this.backgroundFrame,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      status: json['status'] ?? 0,
      data: UserData.fromJson(json['data'] ?? {}),
      backgroundFrame: (json['background_frame'] as List? ?? [])
          .map((e) => BackgroundFrame.fromJson(e))
          .toList(),
    );
  }
}


class UserData {
  final int id;
  final String name;
  final String email;
  final String countryCode;
  final int mlaId;
  final String mobile;
  final String otpCode;
  final String photo;
  final int subcriptionId;
  final int paymentId;
  final String description;
  final String district;
  final String registerAt;
  final String paymentStatus;
  final String verifyStatus;
  final String status;
  final String deviceId;
  final String? mobileVerifiedAt;
  final String? tokenId;
  final String createdAt;
  final String updatedAt;
  final String leadName;
  final String p1Address;

  UserData({
    required this.id,
    required this.name,
    required this.email,
    required this.countryCode,
    required this.mlaId,
    required this.mobile,
    required this.otpCode,
    required this.photo,
    required this.subcriptionId,
    required this.paymentId,
    required this.description,
    required this.district,
    required this.registerAt,
    required this.paymentStatus,
    required this.verifyStatus,
    required this.status,
    required this.deviceId,
    this.mobileVerifiedAt,
    this.tokenId,
    required this.createdAt,
    required this.updatedAt,
    required this.leadName,
    required this.p1Address,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      countryCode: json['country_code']?.toString() ?? '',
      mlaId: json['mla_id'] ?? 0,
      mobile: json['mobile']?.toString() ?? '',
      otpCode: json['otp_code']?.toString() ?? '',
      photo: json['photo'] ?? '',
      subcriptionId: json['subcription_id'] ?? 0,
      paymentId: json['payment_id'] ?? 0,
      description: json['description']?.toString() ?? '',
      district: json['district']?.toString() ?? '',
      registerAt: json['register_at']?.toString() ?? '',
      paymentStatus: json['payment_status']?.toString() ?? '',
      verifyStatus: json['verify_status']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      deviceId: json['device_id']?.toString() ?? '',
      mobileVerifiedAt: json['mobile_verified_at']?.toString(),
      tokenId: json['token_id']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      leadName: json['lead_name']?.toString() ?? '',
      p1Address: json['p1_address']?.toString() ?? '',
    );
  }
}


class BackgroundFrame {
  final int id;
  final String place;
  final String code;
  final String url;
  final int fontType;
  final String fontColor1;
  final String fontColor2;
  final String fontColor3;

  BackgroundFrame({
    required this.id,
    required this.place,
    required this.code,
    required this.url,
    required this.fontType,
    required this.fontColor1,
    required this.fontColor2,
    required this.fontColor3,
  });

  factory BackgroundFrame.fromJson(Map<String, dynamic> json) {
    return BackgroundFrame(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      place: json['place']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      url: json['url'] ?? '',
      fontType: json['font_type'] ?? 0,
      fontColor1: json['font_color1']?.toString() ?? '',
      fontColor2: json['font_color2']?.toString() ?? '',
      fontColor3: json['font_color3']?.toString() ?? '',
    );
  }
}

