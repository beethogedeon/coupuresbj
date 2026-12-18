import '../models/outage_report.dart';
import '../models/zone_status.dart';

/// Contrat d'accès aux données de coupures et de zones.
///
/// L'application consomme uniquement cette interface.
/// Pour passer des mocks à une vraie API, implémentez cette classe
/// (ex: `ApiOutageRepository`) et injectez-la dans `lib/main.dart`.
abstract interface class OutageRepository {
  Future<List<OutageReport>> fetchReports();

  Future<OutageReport> createReport({
    required OutageType type,
    required String zone,
    required String note,
    required double lat,
    required double lng,
  });

  Future<OutageReport?> toggleConfirm(int reportId);

  Future<OutageReport?> toggleDispute(int reportId);

  Future<OutageReport?> updateStatus(int reportId, OutageStatus status);

  Future<List<ZoneInfo>> fetchZones();

  Future<String> loadCurrentZone();

  Future<void> saveCurrentZone(String zone);
}
