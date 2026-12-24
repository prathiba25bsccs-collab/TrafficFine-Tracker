enum NotificationType {
  newChallan,
  dueSoon,
  overdue,
  paymentSuccess,
  paymentUpdate,
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final String? relatedVehicleNumber;
  final String? relatedChallanId;
  final bool isRead;
  final NotificationType type;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.relatedVehicleNumber,
    this.relatedChallanId,
    required this.isRead,
    required this.type,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      createdAt: createdAt,
      relatedVehicleNumber: relatedVehicleNumber,
      relatedChallanId: relatedChallanId,
      isRead: isRead ?? this.isRead,
      type: type,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'relatedVehicleNumber': relatedVehicleNumber,
        'relatedChallanId': relatedChallanId,
        'isRead': isRead,
        'type': type.name,
      };

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      relatedVehicleNumber: map['relatedVehicleNumber'] as String?,
      relatedChallanId: map['relatedChallanId'] as String?,
      isRead: (map['isRead'] as bool?) ?? false,
      type: NotificationType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => NotificationType.paymentUpdate,
      ),
    );
  }
}
