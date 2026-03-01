class UserData {
  final int id;
  final String name;
  final String countryCode;
  final int businessType;
  final int categoryId;
  final String email;
  final String mobile;
  final String otpCode;
  final String photo;
  final int subcriptionId;
  final int paymentId;
  final String businessName;
  final String businessRole;
  final String businessMobileNumber;
  final String logo;
  final String disctrict;
  final String? businessWebsite;
  final String businessAddress;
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

  UserData({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.businessType,
    required this.categoryId,
    required this.email,
    required this.mobile,
    required this.otpCode,
    required this.photo,
    required this.subcriptionId,
    required this.paymentId,
    required this.businessName,
    required this.businessRole,
    required this.businessMobileNumber,
    required this.logo,
    required this.disctrict,
    this.businessWebsite,
    required this.businessAddress,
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
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] as int,
      name: json['name'] as String,
      countryCode: json['country_code'] as String,
      businessType: json['business_type'] as int,
      categoryId: json['category_id'] as int,
      email: json['email'] as String,
      mobile: json['mobile'] as String,
      otpCode: json['otp_code'] as String,
      photo: json['photo'] as String,
      subcriptionId: json['subcription_id'] as int,
      paymentId: json['payment_id'] as int,
      businessName: json['business_name'] as String,
      businessRole: json['business_role'] as String,
      businessMobileNumber: json['business_mobile_number'] as String,
      logo: json['logo'] as String,
      disctrict: json['disctrict'] as String,
      businessWebsite: json['business_website'] as String?,
      businessAddress: json['business_address'] as String,
      registerAt: json['register_at'] as String,
      paymentStatus: json['payment_status'] as String,
      verifyStatus: json['verify_status'] as String,
      status: json['status'] as String,
      deviceId: json['device_id'] as String,
      mobileVerifiedAt: json['mobile_verified_at'] as String?,
      tokenId: json['token_id'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      leadName: json['lead_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country_code': countryCode,
      'business_type': businessType,
      'category_id': categoryId,
      'email': email,
      'mobile': mobile,
      'otp_code': otpCode,
      'photo': photo,
      'subcription_id': subcriptionId,
      'payment_id': paymentId,
      'business_name': businessName,
      'business_role': businessRole,
      'business_mobile_number': businessMobileNumber,
      'logo': logo,
      'disctrict': disctrict,
      'business_website': businessWebsite,
      'business_address': businessAddress,
      'register_at': registerAt,
      'payment_status': paymentStatus,
      'verify_status': verifyStatus,
      'status': status,
      'device_id': deviceId,
      'mobile_verified_at': mobileVerifiedAt,
      'token_id': tokenId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'lead_name': leadName,
    };
  }

  String? operator [](String other) {
    return null;
  }
}

class ResponseData {
  final UserData data;
  final int status;
  final String accessToken;

  ResponseData({
    required this.data,
    required this.status,
    required this.accessToken,
  });

  factory ResponseData.fromJson(Map<String, dynamic> json) {
    return ResponseData(
      data: UserData.fromJson(json['data'] as Map<String, dynamic>),
      status: json['status'] as int,
      accessToken: json['accesstoken'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.toJson(),
      'status': status,
      'accesstoken': accessToken,
    };
  }
}