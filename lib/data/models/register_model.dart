class RegistrationModel {
  final String p1FullName;
  final String p1CountryCode;
  final String p1Mobile;
  final String p1Email;
  final String p1Password;
  final String p1RegisterdAt;
  final String p1CategoryId;
  final String deviceId;

  RegistrationModel({
    required this.p1FullName,
    required this.p1CountryCode,
    required this.p1Mobile,
    required this.p1Email,
    required this.p1Password,
    required this.p1RegisterdAt,
    required this.p1CategoryId,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      "p1_full_name": p1FullName,
      "p1_country_code": p1CountryCode,
      "p1_mobile": p1Mobile,
      "p1_email": p1Email,
      "p1_password": p1Password,
      "p1_registerd_at": p1RegisterdAt,
      "p1_mla_place": p1CategoryId,
      "p1_user_token": deviceId,
    };
  }
}
