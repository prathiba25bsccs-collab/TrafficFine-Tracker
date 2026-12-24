import 'package:flutter/material.dart';

enum ChallanStatus {
  pending,
  paid,
  overdue,
  paymentInitiated,
  verificationRequired,
}

extension ChallanStatusX on ChallanStatus {
  String get label {
    switch (this) {
      case ChallanStatus.pending:
        return 'Pending';
      case ChallanStatus.paid:
        return 'Paid';
      case ChallanStatus.overdue:
        return 'Overdue';
      case ChallanStatus.paymentInitiated:
        return 'Payment Initiated';
      case ChallanStatus.verificationRequired:
        return 'Verification Required';
    }
  }

  Color get color {
    switch (this) {
      case ChallanStatus.pending:
        return const Color(0xFFF57C00);
      case ChallanStatus.paid:
        return const Color(0xFF2E7D32);
      case ChallanStatus.overdue:
        return const Color(0xFFD32F2F);
      case ChallanStatus.paymentInitiated:
        return const Color(0xFF1E88E5);
      case ChallanStatus.verificationRequired:
        return const Color(0xFF6D4C41);
    }
  }

  static ChallanStatus fromName(String name) {
    return ChallanStatus.values.firstWhere(
      (e) => e.name == name,
      orElse: () => ChallanStatus.pending,
    );
  }
}

class Challan {
  final String id;
  final String vehicleNumber;
  final String offenseDescription;
  final String violationCategory;
  final DateTime violationDate;
  final String? violationTime;
  final String violationLocation;
  final double fineAmount;
  final DateTime dueDate;
  final ChallanStatus status;
  final String issuingAuthority;
  final String? officialPaymentUrl;
  final DateTime? paymentDate;

  const Challan({
    required this.id,
    required this.vehicleNumber,
    required this.offenseDescription,
    required this.violationCategory,
    required this.violationDate,
    this.violationTime,
    required this.violationLocation,
    required this.fineAmount,
    required this.dueDate,
    required this.status,
    required this.issuingAuthority,
    this.officialPaymentUrl,
    this.paymentDate,
  });

  Challan copyWith({
    String? id,
    String? vehicleNumber,
    String? offenseDescription,
    String? violationCategory,
    DateTime? violationDate,
    String? violationTime,
    String? violationLocation,
    double? fineAmount,
    DateTime? dueDate,
    ChallanStatus? status,
    String? issuingAuthority,
    String? officialPaymentUrl,
    DateTime? paymentDate,
    bool clearPaymentDate = false,
  }) {
    return Challan(
      id: id ?? this.id,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      offenseDescription: offenseDescription ?? this.offenseDescription,
      violationCategory: violationCategory ?? this.violationCategory,
      violationDate: violationDate ?? this.violationDate,
      violationTime: violationTime ?? this.violationTime,
      violationLocation: violationLocation ?? this.violationLocation,
      fineAmount: fineAmount ?? this.fineAmount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      issuingAuthority: issuingAuthority ?? this.issuingAuthority,
      officialPaymentUrl: officialPaymentUrl ?? this.officialPaymentUrl,
      paymentDate: clearPaymentDate ? null : (paymentDate ?? this.paymentDate),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleNumber': vehicleNumber,
      'offenseDescription': offenseDescription,
      'violationCategory': violationCategory,
      'violationDate': violationDate.toIso8601String(),
      'violationTime': violationTime,
      'violationLocation': violationLocation,
      'fineAmount': fineAmount,
      'dueDate': dueDate.toIso8601String(),
      'status': status.name,
      'issuingAuthority': issuingAuthority,
      'officialPaymentUrl': officialPaymentUrl,
      'paymentDate': paymentDate?.toIso8601String(),
    };
  }

  factory Challan.fromMap(Map<String, dynamic> map) {
    return Challan(
      id: map['id'] as String,
      vehicleNumber: map['vehicleNumber'] as String,
      offenseDescription: map['offenseDescription'] as String,
      violationCategory:
          (map['violationCategory'] as String?) ?? 'Traffic Violation',
      violationDate: DateTime.parse(map['violationDate'] as String),
      violationTime: map['violationTime'] as String?,
      violationLocation: map['violationLocation'] as String,
      fineAmount: (map['fineAmount'] as num).toDouble(),
      dueDate: DateTime.parse(map['dueDate'] as String),
      status: ChallanStatusX.fromName(map['status'] as String),
      issuingAuthority: map['issuingAuthority'] as String,
      officialPaymentUrl: map['officialPaymentUrl'] as String?,
      paymentDate: map['paymentDate'] != null
          ? DateTime.parse(map['paymentDate'] as String)
          : null,
    );
  }
}
