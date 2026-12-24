import '../models/challan.dart';

/// Abstraction for challan data retrieval.
/// Implementations may use an authorized API (e.g., eChallan Parivahan integration)
/// or local mock data for development.
abstract class ChallanRepository {
  Future<List<Challan>> fetchChallansForVehicle(String registrationNumber);
  Future<List<Challan>> fetchChallansForVehicles(
    List<String> registrationNumbers,
  );
  String get sourceName;
  bool get isLive;
}
