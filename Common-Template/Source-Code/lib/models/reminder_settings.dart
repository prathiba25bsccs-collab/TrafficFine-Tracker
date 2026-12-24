class ReminderSettings {
  final bool dueDateReminders;
  final bool overdueAlerts;
  final bool emailAlerts;
  final bool pushNotifications;
  final bool newChallanAlerts;
  final int daysBeforeDue;

  const ReminderSettings({
    required this.dueDateReminders,
    required this.overdueAlerts,
    required this.emailAlerts,
    required this.pushNotifications,
    required this.newChallanAlerts,
    required this.daysBeforeDue,
  });

  ReminderSettings copyWith({
    bool? dueDateReminders,
    bool? overdueAlerts,
    bool? emailAlerts,
    bool? pushNotifications,
    bool? newChallanAlerts,
    int? daysBeforeDue,
  }) {
    return ReminderSettings(
      dueDateReminders: dueDateReminders ?? this.dueDateReminders,
      overdueAlerts: overdueAlerts ?? this.overdueAlerts,
      emailAlerts: emailAlerts ?? this.emailAlerts,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      newChallanAlerts: newChallanAlerts ?? this.newChallanAlerts,
      daysBeforeDue: daysBeforeDue ?? this.daysBeforeDue,
    );
  }

  Map<String, dynamic> toMap() => {
        'dueDateReminders': dueDateReminders,
        'overdueAlerts': overdueAlerts,
        'emailAlerts': emailAlerts,
        'pushNotifications': pushNotifications,
        'newChallanAlerts': newChallanAlerts,
        'daysBeforeDue': daysBeforeDue,
      };

  factory ReminderSettings.fromMap(Map<String, dynamic> map) {
    return ReminderSettings(
      dueDateReminders: (map['dueDateReminders'] as bool?) ?? true,
      overdueAlerts: (map['overdueAlerts'] as bool?) ?? true,
      emailAlerts: (map['emailAlerts'] as bool?) ?? false,
      pushNotifications: (map['pushNotifications'] as bool?) ?? true,
      newChallanAlerts: (map['newChallanAlerts'] as bool?) ?? true,
      daysBeforeDue: (map['daysBeforeDue'] as int?) ?? 3,
    );
  }

  static const defaults = ReminderSettings(
    dueDateReminders: true,
    overdueAlerts: true,
    emailAlerts: false,
    pushNotifications: true,
    newChallanAlerts: true,
    daysBeforeDue: 3,
  );
}
