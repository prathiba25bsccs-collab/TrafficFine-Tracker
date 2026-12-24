import '../models/challan.dart';

class DueReminder {
  const DueReminder({
    required this.challan,
    required this.type,
    required this.daysRemaining,
    required this.dedupeKey,
    required this.title,
    required this.message,
  });

  final Challan challan;
  final String type; // dueSoon | overdue
  final int daysRemaining;
  final String dedupeKey;
  final String title;
  final String message;
}

/// Computes due-date reminders and overdue notices deterministically so that
/// duplicate reminders can be suppressed by dedupe key.
class ReminderScheduler {
  ReminderScheduler._();

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static List<DueReminder> evaluate({
    required Iterable<Challan> challans,
    required int daysBeforeDue,
    bool dueDateRemindersEnabled = true,
    bool overdueAlertsEnabled = true,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final day = DateTime(today.year, today.month, today.day);
    final reminders = <DueReminder>[];

    for (final c in challans) {
      if (c.status == ChallanStatus.paid) continue;
      final days = c.dueDate.difference(day).inDays;

      if (days < 0) {
        if (!overdueAlertsEnabled) continue;
        final key = 'overdue:${c.id}:${_dateKey(c.dueDate)}';
        reminders.add(
          DueReminder(
            challan: c,
            type: 'overdue',
            daysRemaining: days,
            dedupeKey: key,
            title: 'Challan overdue',
            message:
                'Challan ${c.id} for ${c.vehicleNumber} is overdue. Please review payment options.',
          ),
        );
      } else if (days <= daysBeforeDue && dueDateRemindersEnabled) {
        final key = 'due:${c.id}:${_dateKey(c.dueDate)}:$days';
        reminders.add(
          DueReminder(
            challan: c,
            type: 'dueSoon',
            daysRemaining: days,
            dedupeKey: key,
            title: 'Due date reminder',
            message:
                'Challan ${c.id} for ${c.vehicleNumber} is due in $days day${days == 1 ? '' : 's'} (due $_dateKey(c.dueDate)).',
          ),
        );
      }
    }
    return reminders;
  }
}
