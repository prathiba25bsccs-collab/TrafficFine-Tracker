import 'package:uuid/uuid.dart';

import '../models/challan.dart';
import '../models/vehicle.dart';
import '../models/app_notification.dart';

class MockData {
  MockData._();
  static const _uuid = Uuid();

  static List<Vehicle> seedVehicles() {
    return const [
      Vehicle(
        id: 'v1',
        registrationNumber: 'TN09AB1234',
        vehicleType: 'Car',
        nickname: 'Family Car',
      ),
      Vehicle(
        id: 'v2',
        registrationNumber: 'KA01CD5678',
        vehicleType: 'Two Wheeler',
        nickname: 'Office Bike',
      ),
    ];
  }

  static List<Challan> seedChallans() {
    final now = DateTime.now();
    return [
      Challan(
        id: 'CHN-2026-10021',
        vehicleNumber: 'TN09AB1234',
        offenseDescription:
            'Overspeeding beyond permissible limit (68 km/h in 50 km/h zone).',
        violationCategory: 'Speed Violation',
        violationDate: now.subtract(const Duration(days: 5)),
        violationTime: '09:42 AM',
        violationLocation: 'Anna Salai, Chennai, Tamil Nadu',
        fineAmount: 1500,
        dueDate: now.add(const Duration(days: 10)),
        status: ChallanStatus.pending,
        issuingAuthority: 'Chennai Traffic Police',
        officialPaymentUrl: 'https://echallan.parivahan.gov.in/',
      ),
      Challan(
        id: 'CHN-2026-10008',
        vehicleNumber: 'TN09AB1234',
        offenseDescription:
            'Red light signal violation at controlled intersection.',
        violationCategory: 'Signal Violation',
        violationDate: now.subtract(const Duration(days: 20)),
        violationTime: '06:15 PM',
        violationLocation: 'T. Nagar Junction, Chennai, Tamil Nadu',
        fineAmount: 1000,
        dueDate: now.subtract(const Duration(days: 2)),
        status: ChallanStatus.overdue,
        issuingAuthority: 'Chennai Traffic Police',
        officialPaymentUrl: 'https://echallan.parivahan.gov.in/',
      ),
      Challan(
        id: 'CHN-2025-09110',
        vehicleNumber: 'TN09AB1234',
        offenseDescription: 'Parking in no-parking zone.',
        violationCategory: 'Parking Violation',
        violationDate: now.subtract(const Duration(days: 45)),
        violationTime: '11:30 AM',
        violationLocation: 'Nungambakkam, Chennai, Tamil Nadu',
        fineAmount: 500,
        dueDate: now.subtract(const Duration(days: 30)),
        status: ChallanStatus.paid,
        issuingAuthority: 'Greater Chennai Corporation / Traffic',
        officialPaymentUrl: 'https://echallan.parivahan.gov.in/',
        paymentDate: now.subtract(const Duration(days: 32)),
      ),
      Challan(
        id: 'CHN-2026-10034',
        vehicleNumber: 'KA01CD5678',
        offenseDescription: 'Riding without helmet (rider).',
        violationCategory: 'Safety Violation',
        violationDate: now.subtract(const Duration(days: 2)),
        violationTime: '08:10 AM',
        violationLocation: 'MG Road, Bengaluru, Karnataka',
        fineAmount: 500,
        dueDate: now.add(const Duration(days: 13)),
        status: ChallanStatus.pending,
        issuingAuthority: 'Bengaluru Traffic Police',
        officialPaymentUrl: 'https://echallan.parivahan.gov.in/',
      ),
      Challan(
        id: 'CHN-2026-10040',
        vehicleNumber: 'KA01CD5678',
        offenseDescription: 'Use of mobile phone while riding.',
        violationCategory: 'Distracted Driving',
        violationDate: now.subtract(const Duration(days: 1)),
        violationTime: '05:05 PM',
        violationLocation: 'Indiranagar, Bengaluru, Karnataka',
        fineAmount: 1500,
        dueDate: now.add(const Duration(days: 2)),
        status: ChallanStatus.pending,
        issuingAuthority: 'Bengaluru Traffic Police',
        officialPaymentUrl: 'https://echallan.parivahan.gov.in/',
      ),
    ];
  }

  static List<AppNotification> seedNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: _uuid.v4(),
        title: 'New challan issued',
        message: 'A new challan (CHN-2026-10040) was detected for KA01CD5678.',
        createdAt: now.subtract(const Duration(hours: 5)),
        relatedVehicleNumber: 'KA01CD5678',
        relatedChallanId: 'CHN-2026-10040',
        isRead: false,
        type: NotificationType.newChallan,
      ),
      AppNotification(
        id: _uuid.v4(),
        title: 'Due date approaching',
        message: 'Challan CHN-2026-10040 for KA01CD5678 is due in 2 days.',
        createdAt: now.subtract(const Duration(hours: 2)),
        relatedVehicleNumber: 'KA01CD5678',
        relatedChallanId: 'CHN-2026-10040',
        isRead: false,
        type: NotificationType.dueSoon,
      ),
      AppNotification(
        id: _uuid.v4(),
        title: 'Challan overdue',
        message:
            'Challan CHN-2026-10008 for TN09AB1234 is overdue. Please review payment options.',
        createdAt: now.subtract(const Duration(days: 1)),
        relatedVehicleNumber: 'TN09AB1234',
        relatedChallanId: 'CHN-2026-10008',
        isRead: true,
        type: NotificationType.overdue,
      ),
    ];
  }
}
