import '../../models/challan.dart';

enum ChallanFilter { all, pending, paid, overdue }

enum ChallanSort { latest, oldest, highestFine, lowestFine, nearestDue }

class ChallanFilters {
  ChallanFilters._();

  static ChallanStatus effectiveStatus(Challan c, {DateTime? now}) {
    final today = (now ?? DateTime.now());
    final day = DateTime(today.year, today.month, today.day);
    if (c.status == ChallanStatus.pending && c.dueDate.isBefore(day)) {
      return ChallanStatus.overdue;
    }
    return c.status;
  }

  static bool isUnpaid(Challan c, {DateTime? now}) =>
      effectiveStatus(c, now: now) != ChallanStatus.paid;

  static List<Challan> apply({
    required Iterable<Challan> source,
    ChallanFilter filter = ChallanFilter.all,
    ChallanSort sort = ChallanSort.latest,
    DateTime? now,
  }) {
    final list = source.where((c) {
      final status = effectiveStatus(c, now: now);
      switch (filter) {
        case ChallanFilter.all:
          return true;
        case ChallanFilter.pending:
          return status == ChallanStatus.pending ||
              status == ChallanStatus.paymentInitiated ||
              status == ChallanStatus.verificationRequired;
        case ChallanFilter.paid:
          return status == ChallanStatus.paid;
        case ChallanFilter.overdue:
          return status == ChallanStatus.overdue;
      }
    }).toList();

    switch (sort) {
      case ChallanSort.latest:
        list.sort((a, b) => b.violationDate.compareTo(a.violationDate));
      case ChallanSort.oldest:
        list.sort((a, b) => a.violationDate.compareTo(b.violationDate));
      case ChallanSort.highestFine:
        list.sort((a, b) => b.fineAmount.compareTo(a.fineAmount));
      case ChallanSort.lowestFine:
        list.sort((a, b) => a.fineAmount.compareTo(b.fineAmount));
      case ChallanSort.nearestDue:
        list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    }
    return list;
  }
}
