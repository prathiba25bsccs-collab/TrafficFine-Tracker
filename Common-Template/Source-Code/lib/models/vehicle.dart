class Vehicle {
  final String id;
  final String registrationNumber;
  final String vehicleType;
  final String? nickname;

  const Vehicle({
    required this.id,
    required this.registrationNumber,
    required this.vehicleType,
    this.nickname,
  });

  String get displayName {
    if (nickname != null && nickname!.trim().isNotEmpty) {
      return '${nickname!.trim()} ($registrationNumber)';
    }
    return registrationNumber;
  }

  Vehicle copyWith({
    String? id,
    String? registrationNumber,
    String? vehicleType,
    String? nickname,
    bool clearNickname = false,
  }) {
    return Vehicle(
      id: id ?? this.id,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      nickname: clearNickname ? null : (nickname ?? this.nickname),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'registrationNumber': registrationNumber,
      'vehicleType': vehicleType,
      'nickname': nickname,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] as String,
      registrationNumber: map['registrationNumber'] as String,
      vehicleType: map['vehicleType'] as String,
      nickname: map['nickname'] as String?,
    );
  }
}
