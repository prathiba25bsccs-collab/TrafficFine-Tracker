import '../../models/challan.dart';

/// Enforces payment status transitions using verified backend confirmation.
/// Opening an official payment link never marks a challan as paid.
class PaymentStatusService {
  PaymentStatusService._();

  static const List<ChallanStatus> trackableStatuses = [
    ChallanStatus.pending,
    ChallanStatus.paymentInitiated,
    ChallanStatus.verificationRequired,
    ChallanStatus.paid,
    ChallanStatus.overdue,
  ];

  static ChallanStatus onPaymentLinkOpened(Challan current) {
    if (current.status == ChallanStatus.paid) return current.status;
    return ChallanStatus.paymentInitiated;
  }

  static ChallanStatus onVerificationRequested(Challan current) {
    if (current.status == ChallanStatus.paid) return current.status;
    return ChallanStatus.verificationRequired;
  }

  static ChallanStatus onVerifiedPayment(Challan current) {
    // Only called after an authorized backend or verified portal confirmation.
    return ChallanStatus.paid;
  }

  static bool canTransition(ChallanStatus from, ChallanStatus to) {
    if (from == to) return true;
    if (from == ChallanStatus.paid) return false;
    return trackableStatuses.contains(to);
  }
}
