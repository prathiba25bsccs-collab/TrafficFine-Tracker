import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trafficfine_tracker/models/challan.dart';
import 'package:trafficfine_tracker/models/reminder_settings.dart';
import 'package:trafficfine_tracker/models/vehicle.dart';
import 'package:trafficfine_tracker/services/app_state.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  test('seeds sample data and computes totals', () async {
    final state = AppState();
    await state.initialize();
    expect(state.vehicles, isNotEmpty);
    expect(state.challans, isNotEmpty);
    expect(state.totalPendingFine, greaterThan(0));
    expect(state.isUsingMockData, isTrue);
  });

  test('add, edit and remove vehicles', () async {
    final state = AppState();
    await state.initialize();
    final initial = state.vehicles.length;
    const v = Vehicle(
      id: 'v-test',
      registrationNumber: 'MH 12 XY 9876',
      vehicleType: 'Car',
    );
    expect(await state.addVehicle(v), isNull);
    expect(state.vehicles.length, initial + 1);
    expect(await state.addVehicle(v), isNotNull); // duplicate

    await state.updateVehicle(v.copyWith(nickname: 'Test Car'));
    expect(state.getVehicleByNumber('MH12XY9876')?.nickname, 'Test Car');

    await state.removeVehicle('v-test');
    expect(state.vehicles.length, initial);
  });

  test('search returns matching challans only', () async {
    final state = AppState();
    await state.initialize();
    final results = await state.searchChallans('TN 09 AB 1234');
    expect(results, isNotEmpty);
    expect(results.every((c) => c.vehicleNumber == 'TN09AB1234'), isTrue);
  });

  test('payment link opening does not mark challan paid', () async {
    final state = AppState();
    await state.initialize();
    final c = state.challans.first;
    expect(c.status == ChallanStatus.paid, isFalse);
    await state.markPaymentInitiated(c.id);
    expect(state.getChallanById(c.id)?.status, ChallanStatus.paymentInitiated);
    expect(state.getChallanById(c.id)?.status == ChallanStatus.paid, isFalse);
    await state.markChallanPaid(c.id);
    expect(state.getChallanById(c.id)?.status, ChallanStatus.paid);
    expect(state.getChallanById(c.id)?.paymentDate, isNotNull);
  });

  test('notifications support read state and deduped reminders', () async {
    final state = AppState();
    await state.initialize();
    final before = state.notifications.length;
    await state.refreshDerivedAlerts();
    final after = state.notifications.length;
    await state.refreshDerivedAlerts();
    expect(state.notifications.length, after); // no duplicates
    expect(after, greaterThanOrEqualTo(before));
    final first = state.notifications.first;
    await state.markNotificationRead(first.id);
    expect(
      state.notifications.firstWhere((n) => n.id == first.id).isRead,
      isTrue,
    );
  });

  test('settings update persists', () async {
    final state = AppState();
    await state.initialize();
    await state.updateSettings(
      ReminderSettings.defaults.copyWith(daysBeforeDue: 5),
    );
    expect(state.settings.daysBeforeDue, 5);
  });
}
