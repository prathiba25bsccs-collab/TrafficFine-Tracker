class UserProfile {
  final String fullName;
  final String email;
  final String mobile;

  const UserProfile({
    required this.fullName,
    required this.email,
    required this.mobile,
  });

  UserProfile copyWith({String? fullName, String? email, String? mobile}) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
    );
  }

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'email': email,
        'mobile': mobile,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      fullName: (map['fullName'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      mobile: (map['mobile'] as String?) ?? '',
    );
  }

  static const empty = UserProfile(fullName: '', email: '', mobile: '');
}
