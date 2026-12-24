import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/challan.dart';
import '../models/vehicle.dart';
import '../models/user_profile.dart';
import '../models/app_notification.dart';
import '../models/reminder_settings.dart';
import 'challan_repository.dart';
import 'mock_challan_repository.dart';
import 'mock_data.dart';
import 'new_challan_detector.dart';
import 'payment_status_service.dart';
import 'reminder_scheduler.dart';

class AppState extends ChangeNotifier {
  static const _kOnboarded = 'onboarded';
  static const _kLoggedIn = 'logged_in';
  static const _kUser = 'user_profile';
  static const _kUsers = 'registered_users'; // local demo auth only
  static const _kVehicles = 'vehicles';
  static const _kChallans = 'challans';
  static const _kNotifications = 'notifications';
  static const _kSettings = 'reminder_settings';
  static const _kReminderKeys = 'reminder_keys';
  static const _kKnownChallanIds = 'known_challan_ids';
  static const _kThemeMode = 'theme_mode';

  final Uuid _uuid = const Uuid();
  SharedPreferences? _prefs;

  bool _initialized = false;
  bool _onboarded = false;
  bool _loggedIn = false;
  ThemeMode _themeMode = ThemeMode.system;

  UserProfile _profile = UserProfile.empty;
  List<Vehicle> _vehicles = [];
  List<Challan> _challans = [];
  List<AppNotification> _notifications = [];
  ReminderSettings _settings = ReminderSettings.defaults;
  final Set<String> _reminderKeys = {};
  final Set<String> _knownChallanIds = {};

  // demo auth store: email -> {password,name,mobile}
  Map<String, Map<String, String>> _users = {};

  late ChallanRepository _challanRepository;

  // getters
  bool get initialized => _initialized;
  bool get onboarded => _onboarded;
  bool get loggedIn => _loggedIn;
  ThemeMode get themeMode => _themeMode;
  UserProfile get profile => _profile;
  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);
  List<Challan> get challans => List.unmodifiable(_challans);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  ReminderSettings get settings => _settings;
  ChallanRepository get challanRepository => _challanRepository;
  bool get isUsingMockData => !_challanRepository.isLive;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  List<Challan> get pendingChallans => _challans
      .where(
        (c) =>
            c.status == ChallanStatus.pending ||
            c.status == ChallanStatus.overdue ||
            c.status == ChallanStatus.paymentInitiated ||
            c.status == ChallanStatus.verificationRequired,
      )
      .toList();

  double get totalPendingFine => _challans
      .where(
        (c) =>
            c.status == ChallanStatus.pending ||
            c.status == ChallanStatus.overdue ||
            c.status == ChallanStatus.paymentInitiated ||
            c.status == ChallanStatus.verificationRequired,
      )
      .fold(0.0, (sum, c) => sum + c.fineAmount);

  List<Challan> get recentChallans {
    final list = [..._challans];
    list.sort((a, b) => b.violationDate.compareTo(a.violationDate));
    return list.take(5).toList();
  }

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _onboarded = _prefs!.getBool(_kOnboarded) ?? false;
    _loggedIn = _prefs!.getBool(_kLoggedIn) ?? false;
    _themeMode = _themeModeFromName(_prefs!.getString(_kThemeMode));

    _loadProfile();
    _loadUsers();
    _loadVehicles();
    _loadChallans();
    _loadNotifications();
    _loadSettings();
    _loadReminderKeys();
    _loadKnownChallanIds();

    // Seed sample data on first run so the app is usable/explorable.
    if (_vehicles.isEmpty && _challans.isEmpty) {
      _vehicles = MockData.seedVehicles();
      _challans = MockData.seedChallans();
      _notifications = MockData.seedNotifications();
      _knownChallanIds.addAll(_challans.map((c) => c.id));
      await _persistVehicles();
      await _persistChallans();
      await _persistNotifications();
      await _persistKnownChallanIds();
    }

    _challanRepository = MockChallanRepository(_challans);

    // Refresh reminder/overdue statuses on startup.
    await refreshDerivedAlerts();

    _initialized = true;
    notifyListeners();
  }

  ThemeMode _themeModeFromName(String? name) {
    switch (name) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _themeModeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  void _loadProfile() {
    final raw = _prefs?.getString(_kUser);
    if (raw == null) return;
    try {
      _profile = UserProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {}
  }

  void _loadUsers() {
    final raw = _prefs?.getString(_kUsers);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _users = decoded.map(
        (k, v) => MapEntry(k, Map<String, String>.from(v as Map)),
      );
    } catch (_) {}
  }

  void _loadVehicles() {
    final raw = _prefs?.getString(_kVehicles);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List).cast<dynamic>();
      _vehicles =
          list.map((e) => Vehicle.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {}
  }

  void _loadChallans() {
    final raw = _prefs?.getString(_kChallans);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List).cast<dynamic>();
      _challans =
          list.map((e) => Challan.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {}
  }

  void _loadNotifications() {
    final raw = _prefs?.getString(_kNotifications);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List).cast<dynamic>();
      _notifications = list
          .map((e) => AppNotification.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {}
  }

  void _loadSettings() {
    final raw = _prefs?.getString(_kSettings);
    if (raw == null) return;
    try {
      _settings = ReminderSettings.fromMap(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {}
  }

  void _loadReminderKeys() {
    final list = _prefs?.getStringList(_kReminderKeys);
    if (list != null) _reminderKeys.addAll(list);
  }

  void _loadKnownChallanIds() {
    final list = _prefs?.getStringList(_kKnownChallanIds);
    if (list != null) _knownChallanIds.addAll(list);
  }

  Future<void> _persistProfile() async =>
      _prefs?.setString(_kUser, jsonEncode(_profile.toMap()));
  Future<void> _persistUsers() async =>
      _prefs?.setString(_kUsers, jsonEncode(_users));
  Future<void> _persistVehicles() async => _prefs?.setString(
        _kVehicles,
        jsonEncode(_vehicles.map((e) => e.toMap()).toList()),
      );
  Future<void> _persistChallans() async => _prefs?.setString(
        _kChallans,
        jsonEncode(_challans.map((e) => e.toMap()).toList()),
      );
  Future<void> _persistNotifications() async => _prefs?.setString(
        _kNotifications,
        jsonEncode(_notifications.map((e) => e.toMap()).toList()),
      );
  Future<void> _persistSettings() async =>
      _prefs?.setString(_kSettings, jsonEncode(_settings.toMap()));
  Future<void> _persistReminderKeys() async =>
      _prefs?.setStringList(_kReminderKeys, _reminderKeys.toList());
  Future<void> _persistKnownChallanIds() async =>
      _prefs?.setStringList(_kKnownChallanIds, _knownChallanIds.toList());

  // --- Onboarding / Auth (local demo; no external auth provider connected) ---
  Future<void> completeOnboarding() async {
    _onboarded = true;
    await _prefs?.setBool(_kOnboarded, true);
    notifyListeners();
  }

  /// Local demo registration. Stores credentials locally on-device for prototype use.
  /// NOT a production authentication system.
  Future<String?> register({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      return 'An account with this email already exists.';
    }
    _users[key] = {
      'password': password,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'mobile': mobile.trim(),
    };
    _profile = UserProfile(
      fullName: fullName.trim(),
      email: email.trim(),
      mobile: mobile.trim(),
    );
    _loggedIn = true;
    _onboarded = true;
    await _persistUsers();
    await _persistProfile();
    await _prefs?.setBool(_kLoggedIn, true);
    await _prefs?.setBool(_kOnboarded, true);
    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    final record = _users[key];
    if (record == null) return 'No account found for this email.';
    if (record['password'] != password) return 'Incorrect password.';
    _profile = UserProfile(
      fullName: record['fullName'] ?? '',
      email: record['email'] ?? email.trim(),
      mobile: record['mobile'] ?? '',
    );
    _loggedIn = true;
    _onboarded = true;
    await _persistProfile();
    await _prefs?.setBool(_kLoggedIn, true);
    await _prefs?.setBool(_kOnboarded, true);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _loggedIn = false;
    await _prefs?.setBool(_kLoggedIn, false);
    notifyListeners();
  }

  /// Local demo password reset (no email delivery). Returns error message or null.
  Future<String?> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final key = email.trim().toLowerCase();
    final record = _users[key];
    if (record == null) return 'No account found for this email.';
    record['password'] = newPassword;
    _users[key] = record;
    await _persistUsers();
    return null;
  }

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    // Keep auth record in sync for demo.
    final key = profile.email.trim().toLowerCase();
    if (key.isNotEmpty && _users.containsKey(key)) {
      _users[key]!['fullName'] = profile.fullName;
      _users[key]!['email'] = profile.email.trim();
      _users[key]!['mobile'] = profile.mobile;
      await _persistUsers();
    }
    await _persistProfile();
    notifyListeners();
  }

  // --- Theme / settings ---
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs?.setString(_kThemeMode, _themeModeName(mode));
    notifyListeners();
  }

  Future<void> updateSettings(ReminderSettings settings) async {
    _settings = settings;
    await _persistSettings();
    notifyListeners();
  }

  // --- Vehicles ---
  Future<String?> addVehicle(Vehicle vehicle) async {
    final normalized = vehicle.registrationNumber.toUpperCase().replaceAll(
          ' ',
          '',
        );
    final exists = _vehicles.any(
      (v) =>
          v.registrationNumber.toUpperCase().replaceAll(' ', '') == normalized,
    );
    if (exists) return 'This vehicle is already registered.';
    _vehicles = [
      ..._vehicles,
      vehicle.copyWith(
        registrationNumber: vehicle.registrationNumber.toUpperCase().trim(),
      ),
    ];
    await _persistVehicles();
    notifyListeners();
    return null;
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    _vehicles = _vehicles.map((v) => v.id == vehicle.id ? vehicle : v).toList();
    await _persistVehicles();
    notifyListeners();
  }

  Future<void> removeVehicle(String id) async {
    _vehicles = _vehicles.where((v) => v.id != id).toList();
    await _persistVehicles();
    notifyListeners();
  }

  Vehicle? getVehicleByNumber(String number) {
    final normalized = number.toUpperCase().replaceAll(' ', '');
    for (final v in _vehicles) {
      if (v.registrationNumber.toUpperCase().replaceAll(' ', '') == normalized) {
        return v;
      }
    }
    return null;
  }

  // --- Challans ---
  List<Challan> challansForVehicle(String registrationNumber) {
    final normalized = registrationNumber.toUpperCase().replaceAll(' ', '');
    final list = _challans
        .where(
          (c) =>
              c.vehicleNumber.toUpperCase().replaceAll(' ', '') == normalized,
        )
        .toList();
    list.sort((a, b) => b.violationDate.compareTo(a.violationDate));
    return list;
  }

  Challan? getChallanById(String id) {
    try {
      return _challans.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<Challan>> searchChallans(String registrationNumber) async {
    final results = await _challanRepository.fetchChallansForVehicle(
      registrationNumber,
    );
    // Merge any known updates (status changes/local tracking) into fetched results.
    final merged = results.map((fetched) {
      final local = getChallanById(fetched.id);
      if (local == null) return fetched;
      // Preserve local status progression if it is more advanced.
      return fetched.copyWith(
        status: local.status,
        paymentDate: local.paymentDate,
      );
    }).toList();

    // Also ensure fetched challans exist in local store (so history/alerts work).
    bool changed = false;
    for (final c in merged) {
      final idx = _challans.indexWhere((x) => x.id == c.id);
      if (idx == -1) {
        _challans = [..._challans, c];
        changed = true;
      }
    }
    if (changed) {
      await _persistChallans();
      _challanRepository = MockChallanRepository(_challans);
      await _checkForNewChallans(merged, registrationNumber);
    }
    notifyListeners();
    return merged;
  }

  Future<void> markPaymentInitiated(String challanId) async {
    _challans = _challans.map((c) {
      if (c.id != challanId) return c;
      if (c.status == ChallanStatus.paid) return c;
      return c.copyWith(status: ChallanStatus.paymentInitiated);
    }).toList();
    await _persistChallans();
    await _addNotification(
      title: 'Payment initiated',
      message:
          'Payment was initiated for challan $challanId. Confirm status after completing payment on the official portal.',
      type: NotificationType.paymentUpdate,
      relatedChallanId: challanId,
      relatedVehicleNumber: getChallanById(challanId)?.vehicleNumber,
    );
    notifyListeners();
  }

  /// Manual confirmation based on verified info from official portal/user confirmation.
  Future<void> markChallanPaid(
    String challanId, {
    DateTime? paymentDate,
  }) async {
    _challans = _challans.map((c) {
      if (c.id != challanId) return c;
      final updatedStatus = PaymentStatusService.onVerifiedPayment(c);
      return c.copyWith(
        status: updatedStatus,
        paymentDate: paymentDate ?? DateTime.now(),
      );
    }).toList();
    await _persistChallans();
    await _addNotification(
      title: 'Payment confirmed',
      message: 'Challan $challanId was marked as paid.',
      type: NotificationType.paymentSuccess,
      relatedChallanId: challanId,
      relatedVehicleNumber: getChallanById(challanId)?.vehicleNumber,
    );
    notifyListeners();
  }

  Future<void> markVerificationRequired(String challanId) async {
    _challans = _challans.map((c) {
      if (c.id != challanId) return c;
      if (c.status == ChallanStatus.paid) return c;
      return c.copyWith(status: ChallanStatus.verificationRequired);
    }).toList();
    await _persistChallans();
    await _addNotification(
      title: 'Payment verification required',
      message:
          'Challan $challanId needs payment verification. Check the official portal for the final status.',
      type: NotificationType.paymentUpdate,
      relatedChallanId: challanId,
      relatedVehicleNumber: getChallanById(challanId)?.vehicleNumber,
    );
    notifyListeners();
  }

  // --- Notifications & reminders ---
  Future<void> _addNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? relatedVehicleNumber,
    String? relatedChallanId,
    String? dedupeKey,
  }) async {
    if (dedupeKey != null) {
      if (_reminderKeys.contains(dedupeKey)) return;
      _reminderKeys.add(dedupeKey);
      await _persistReminderKeys();
    }
    // Respect basic category preferences.
    if (type == NotificationType.dueSoon && !_settings.dueDateReminders) return;
    if (type == NotificationType.overdue && !_settings.overdueAlerts) return;
    if (type == NotificationType.newChallan && !_settings.newChallanAlerts) {
      return;
    }

    final n = AppNotification(
      id: _uuid.v4(),
      title: title,
      message: message,
      createdAt: DateTime.now(),
      relatedVehicleNumber: relatedVehicleNumber,
      relatedChallanId: relatedChallanId,
      isRead: false,
      type: type,
    );
    _notifications = [n, ..._notifications];
    await _persistNotifications();
  }

  Future<void> markNotificationRead(String id) async {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    await _persistNotifications();
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _persistNotifications();
    notifyListeners();
  }

  Future<void> clearNotifications() async {
    _notifications = [];
    await _persistNotifications();
    notifyListeners();
  }

  Future<void> refreshDerivedAlerts() async {
    final now = DateTime.now();
    bool changedChallans = false;

    for (int i = 0; i < _challans.length; i++) {
      final c = _challans[i];
      final isPayable = c.status == ChallanStatus.pending ||
          c.status == ChallanStatus.paymentInitiated ||
          c.status == ChallanStatus.verificationRequired;
      if (isPayable &&
          c.dueDate.isBefore(DateTime(now.year, now.month, now.day))) {
        _challans[i] = c.copyWith(status: ChallanStatus.overdue);
        changedChallans = true;
      }
    }

    final reminders = ReminderScheduler.evaluate(
      challans: _challans,
      daysBeforeDue: _settings.daysBeforeDue,
      dueDateRemindersEnabled: _settings.dueDateReminders,
      overdueAlertsEnabled: _settings.overdueAlerts,
      now: now,
    );
    for (final r in reminders) {
      await _addNotification(
        title: r.title,
        message: r.message,
        type: r.type == 'overdue'
            ? NotificationType.overdue
            : NotificationType.dueSoon,
        relatedVehicleNumber: r.challan.vehicleNumber,
        relatedChallanId: r.challan.id,
        dedupeKey: r.dedupeKey,
      );
    }

    await _detectNewChallansForRegisteredVehicles();

    if (changedChallans) {
      await _persistChallans();
      _challanRepository = MockChallanRepository(_challans);
    }
    notifyListeners();
  }

  Future<void> _checkForNewChallans(
    List<Challan> fetched,
    String vehicleNumber,
  ) async {
    final newRecords = NewChallanDetector.detect(
      fetched: fetched,
      knownIds: _knownChallanIds,
    );
    for (final c in newRecords) {
      _knownChallanIds.add(c.id);
      await _addNotification(
        title: 'New challan detected',
        message:
            'A challan (${c.id}) was found for $vehicleNumber. Tap to view details.',
        type: NotificationType.newChallan,
        relatedVehicleNumber: vehicleNumber,
        relatedChallanId: c.id,
        dedupeKey: 'new:${c.id}',
      );
    }
    await _persistKnownChallanIds();
  }

  Future<void> _detectNewChallansForRegisteredVehicles() async {
    final registered = _vehicles
        .map((v) => v.registrationNumber.toUpperCase().replaceAll(' ', ''))
        .toSet();
    final candidates = _challans
        .where(
          (c) => registered.contains(
            c.vehicleNumber.toUpperCase().replaceAll(' ', ''),
          ),
        )
        .toList();
    final newRecords = NewChallanDetector.detect(
      fetched: candidates,
      knownIds: _knownChallanIds,
    );
    for (final c in newRecords) {
      _knownChallanIds.add(c.id);
      await _addNotification(
        title: 'New challan issued',
        message: 'A new challan (${c.id}) was detected for ${c.vehicleNumber}.',
        type: NotificationType.newChallan,
        relatedVehicleNumber: c.vehicleNumber,
        relatedChallanId: c.id,
        dedupeKey: 'new:${c.id}',
      );
    }
    await _persistKnownChallanIds();
  }
}
