import '../models/challan.dart';
import 'challan_repository.dart';

/// Mock implementation used for development when an authorized challan API is unavailable.
/// DO NOT present this as live government data.
class MockChallanRepository implements ChallanRepository {
  final List<Challan> _records;

  MockChallanRepository(this._records);

  @override
  String get sourceName => 'Sample data (no authorized API connected)';

  @override
  bool get isLive => false;

  @override
  Future<List<Challan>> fetchChallansForVehicle(
    String registrationNumber,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final normalized = registrationNumber.toUpperCase().replaceAll(' ', '');
    return _records
        .where(
          (c) =>
              c.vehicleNumber.toUpperCase().replaceAll(' ', '') == normalized,
        )
        .toList()
      ..sort((a, b) => b.violationDate.compareTo(a.violationDate));
  }

  @override
  Future<List<Challan>> fetchChallansForVehicles(
    List<String> registrationNumbers,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final normalized = registrationNumbers
        .map((n) => n.toUpperCase().replaceAll(' ', ''))
        .toSet();
    return _records
        .where(
          (c) => normalized.contains(
            c.vehicleNumber.toUpperCase().replaceAll(' ', ''),
          ),
        )
        .toList()
      ..sort((a, b) => b.violationDate.compareTo(a.violationDate));
  }
}
