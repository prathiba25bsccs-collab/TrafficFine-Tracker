import 'package:flutter_test/flutter_test.dart';
import 'package:trafficfine_tracker/core/utils/validators.dart';
import 'package:trafficfine_tracker/models/challan.dart';

void main() {
  group('Vehicle registration validation', () {
    test('accepts standard Indian formats', () {
      expect(Validators.vehicleNumber('TN09AB1234'), isNull);
      expect(Validators.vehicleNumber('TN 09 AB 1234'), isNull);
      expect(Validators.vehicleNumber('KA-01-CD-5678'), isNull);
      expect(Validators.vehicleNumber('DL1CAB1234'), isNull);
    });

    test('rejects invalid formats', () {
      expect(Validators.vehicleNumber(''), isNotNull);
      expect(Validators.vehicleNumber('ABC1234'), isNotNull);
      expect(Validators.vehicleNumber('TN09AB123'), isNotNull);
      expect(Validators.vehicleNumber('TN 09 AB 12345'), isNotNull);
    });

    test('normalizes registration number', () {
      expect(
        Validators.normalizeVehicleNumber(' tn  09 ab 1234 '),
        'TN 09 AB 1234',
      );
    });
  });

  group('Field validators', () {
    test('email validation', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('bad-email'), isNotNull);
    });
    test('mobile validation', () {
      expect(Validators.mobile('9876543210'), isNull);
      expect(Validators.mobile('123'), isNotNull);
    });
    test('password validation', () {
      expect(Validators.password('password123'), isNull);
      expect(Validators.password('short'), isNotNull);
      expect(Validators.confirmPassword('password123', 'password123'), isNull);
      expect(Validators.confirmPassword('other1234', 'password123'), isNotNull);
    });
  });

  group('Challan model', () {
    test('round trips through map', () {
      final c = Challan(
        id: 'CHN-1',
        vehicleNumber: 'TN09AB1234',
        offenseDescription: 'Overspeeding',
        violationCategory: 'Speed',
        violationDate: DateTime(2026, 1, 2),
        violationLocation: 'Chennai',
        fineAmount: 1000,
        dueDate: DateTime(2026, 1, 20),
        status: ChallanStatus.pending,
        issuingAuthority: 'Chennai Traffic Police',
        officialPaymentUrl: 'https://echallan.parivahan.gov.in/',
      );
      final decoded = Challan.fromMap(c.toMap());
      expect(decoded.id, c.id);
      expect(decoded.fineAmount, c.fineAmount);
      expect(decoded.status, ChallanStatus.pending);
    });
  });
}
