import 'package:flutter_test/flutter_test.dart';
import 'package:trafficfine_tracker/core/utils/challan_filters.dart';
import 'package:trafficfine_tracker/models/challan.dart';
import 'package:trafficfine_tracker/services/new_challan_detector.dart';
import 'package:trafficfine_tracker/services/payment_status_service.dart';
import 'package:trafficfine_tracker/services/reminder_scheduler.dart';
import 'package:trafficfine_tracker/services/secure_links.dart';

Challan sampleChallan({
  String id = 'CHN-TEST-1',
  double fine = 1000,
  DateTime? dueDate,
  ChallanStatus status = ChallanStatus.pending,
}) {
  return Challan(
    id: id,
    vehicleNumber: 'TN09AB1234',
    offenseDescription: 'Overspeeding',
    violationCategory: 'Speed',
    violationDate: DateTime(2026, 1, 2),
    violationLocation: 'Chennai',
    fineAmount: fine,
    dueDate: dueDate ?? DateTime(2026, 2, 1),
    status: status,
    issuingAuthority: 'Chennai Traffic Police',
    officialPaymentUrl: 'https://echallan.parivahan.gov.in/',
  );
}

void main() {
  group('SecureLinks', () {
    test('accepts only HTTPS government payment URLs', () {
      expect(
          SecureLinks.isOfficialPaymentUrl(
              'https://echallan.parivahan.gov.in/'),
          isTrue);
      expect(
          SecureLinks.isOfficialPaymentUrl('https://tn.parivahan.gov.in/pay'),
          isTrue);
      expect(
          SecureLinks.isOfficialPaymentUrl('http://echallan.parivahan.gov.in/'),
          isFalse);
      expect(
          SecureLinks.isOfficialPaymentUrl(
              'https://evil.example.com/?next=echallan.parivahan.gov.in'),
          isFalse);
      expect(
          SecureLinks.isOfficialPaymentUrl(
              'https://echallan.parivahan.gov.in/#frag'),
          isFalse);
      expect(SecureLinks.isOfficialPaymentUrl(null), isFalse);
      expect(SecureLinks.validateOfficialPaymentUrl('https://example.com'),
          isNotNull);
    });
  });

  group('ChallanFilters', () {
    final now = DateTime(2026, 1, 15);
    final list = [
      sampleChallan(id: 'A', fine: 500, dueDate: DateTime(2026, 1, 20)),
      sampleChallan(id: 'B', fine: 2000, dueDate: DateTime(2026, 1, 10)),
      sampleChallan(id: 'C', fine: 1000, status: ChallanStatus.paid),
    ];

    test('derives overdue status from due date', () {
      expect(ChallanFilters.effectiveStatus(list[0], now: now),
          ChallanStatus.pending);
      expect(ChallanFilters.effectiveStatus(list[1], now: now),
          ChallanStatus.overdue);
      expect(ChallanFilters.isUnpaid(list[2], now: now), isFalse);
    });

    test('filters by status and sorts by fine and due date', () {
      final pending = ChallanFilters.apply(
        source: list,
        filter: ChallanFilter.pending,
        sort: ChallanSort.highestFine,
        now: now,
      );
      expect(pending.map((c) => c.id), ['A']);

      final byFine = ChallanFilters.apply(
        source: list,
        sort: ChallanSort.highestFine,
        now: now,
      );
      expect(byFine.map((c) => c.id), ['B', 'C', 'A']);

      final paid = ChallanFilters.apply(
        source: list,
        filter: ChallanFilter.paid,
        now: now,
      );
      expect(paid.map((c) => c.id), ['C']);

      final overdue = ChallanFilters.apply(
        source: list,
        filter: ChallanFilter.overdue,
        now: now,
      );
      expect(overdue.map((c) => c.id), ['B']);

      final nearest = ChallanFilters.apply(
        source: list,
        sort: ChallanSort.nearestDue,
        now: now,
      );
      expect(nearest.first.id, 'B');
    });
  });

  group('PaymentStatusService', () {
    test('opening a link only initiates payment and paid is terminal', () {
      final c = sampleChallan();
      final initiated = PaymentStatusService.onPaymentLinkOpened(c);
      expect(initiated, ChallanStatus.paymentInitiated);
      expect(PaymentStatusService.canTransition(c.status, initiated), isTrue);
      expect(PaymentStatusService.onVerificationRequested(c),
          ChallanStatus.verificationRequired);
      expect(PaymentStatusService.onVerifiedPayment(c), ChallanStatus.paid);
      expect(
        PaymentStatusService.canTransition(
            ChallanStatus.paid, ChallanStatus.pending),
        isFalse,
      );
    });
  });

  group('ReminderScheduler and NewChallanDetector', () {
    test('produces dedupeable due and overdue reminders', () {
      final now = DateTime(2026, 1, 15);
      final list = [
        sampleChallan(id: 'A', dueDate: DateTime(2026, 1, 18)),
        sampleChallan(id: 'B', dueDate: DateTime(2026, 1, 10)),
        sampleChallan(id: 'C', status: ChallanStatus.paid),
      ];
      final reminders = ReminderScheduler.evaluate(
        challans: list,
        daysBeforeDue: 3,
        now: now,
      );
      expect(reminders.map((r) => r.type), ['dueSoon', 'overdue']);
      expect(reminders.map((r) => r.dedupeKey).toSet().length, 2);
    });

    test('detects only unknown challan IDs', () {
      final found = NewChallanDetector.detect(
        fetched: [sampleChallan(id: 'A'), sampleChallan(id: 'B')],
        knownIds: {'A'},
      );
      expect(found.map((c) => c.id), ['B']);
    });
  });
}
