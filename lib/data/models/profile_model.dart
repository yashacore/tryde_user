import 'dart:convert';

/// =======================================
/// MAIN RESPONSE MODEL
/// =======================================
class ProfileResponse {
  final String msg;
  final UserProfile data;

  ProfileResponse({required this.msg, required this.data});

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      msg: json['msg'] ?? '',
      data: UserProfile.fromJson(json['data']),
    );
  }
}

/// =======================================
/// USER PROFILE MODEL
/// =======================================
class UserProfile {
  final int id;
  final String mobile;
  final String? email;
  final String name;
  final String? profileImage;
  final Address address;
  final String role;

  UserProfile({
    required this.id,
    required this.mobile,
    required this.email,
    required this.name,
    required this.profileImage,
    required this.address,
    required this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    /// ⭐ address comes as STRING → decode it
    final addressString = json['address'] ?? "{}";
    final addressMap = jsonDecode(addressString);

    return UserProfile(
      id: json['id'],
      mobile: json['mobile'] ?? '',
      email: json['email'],
      name: json['name'] ?? '',
      profileImage: json['profile_image'],
      address: Address.fromJson(addressMap),
      role: json['role'] ?? '',
    );
  }
}

/// =======================================
/// ADDRESS MODEL
/// =======================================
class Address {
  final String line;
  final String city;
  final String state;

  Address({required this.line, required this.city, required this.state});

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      line: json['line'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
    );
  }
}
