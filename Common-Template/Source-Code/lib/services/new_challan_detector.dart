import '../models/challan.dart';

class NewChallanDetector {
  NewChallanDetector._();

  /// Returns challans from [fetched] whose IDs are not present in [knownIds].
  static List<Challan> detect({
    required Iterable<Challan> fetched,
    required Set<String> knownIds,
  }) {
    return fetched.where((c) => !knownIds.contains(c.id)).toList();
  }
}
