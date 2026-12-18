import 'dart:math';

import '../models/outage_report.dart';
import '../models/zone_status.dart';
import '../services/outage_service.dart';
import 'outage_repository.dart';

/// Implémentation locale (mock + persistance SharedPreferences) de [OutageRepository].
///
/// Remplaçable par une implémentation API REST sans modifier les stores,
/// contrôleurs ou vues.
class MockOutageRepository implements OutageRepository {
  List<OutageReport> _cache = [];

  List<OutageReport> _ensureLoaded() {
    if (_cache.isEmpty) {
      _cache = List<OutageReport>.from(OutageService.loadReports());
    }
    return _cache;
  }

  @override
  Future<List<OutageReport>> fetchReports() async {
    return List<OutageReport>.unmodifiable(_ensureLoaded());
  }

  @override
  Future<OutageReport> createReport({
    required OutageType type,
    required String zone,
    required String note,
    required double lat,
    required double lng,
  }) async {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');

    final report = OutageReport(
      id: now.millisecondsSinceEpoch,
      type: type,
      status: OutageStatus.ongoing,
      zone: zone,
      timeAgo: "À l'instant",
      exactTime: '$hh:$mm',
      note: note.trim(),
      confirmations: 1,
      disputes: 0,
      confirmedByMe: true,
      disputedByMe: false,
      isMine: true,
      lat: lat,
      lng: lng,
    );

    final list = _ensureLoaded();
    _cache = [report, ...list];
    await OutageService.saveReports(_cache);
    return report;
  }

  @override
  Future<OutageReport?> toggleConfirm(int reportId) async {
    final list = List<OutageReport>.from(_ensureLoaded());
    final index = list.indexWhere((r) => r.id == reportId);
    if (index == -1) return null;

    final item = list[index];
    final updated = item.confirmedByMe
        ? item.copyWith(
            confirmedByMe: false,
            confirmations: max(1, item.confirmations - 1),
          )
        : item.copyWith(
            confirmedByMe: true,
            confirmations: item.confirmations + 1,
            disputedByMe: false,
            disputes: item.disputedByMe
                ? max(0, item.disputes - 1)
                : item.disputes,
          );

    list[index] = updated;
    _cache = list;
    await OutageService.saveReports(_cache);
    return updated;
  }

  @override
  Future<OutageReport?> toggleDispute(int reportId) async {
    final list = List<OutageReport>.from(_ensureLoaded());
    final index = list.indexWhere((r) => r.id == reportId);
    if (index == -1) return null;

    final item = list[index];
    final updated = item.disputedByMe
        ? item.copyWith(
            disputedByMe: false,
            disputes: max(0, item.disputes - 1),
          )
        : item.copyWith(
            disputedByMe: true,
            disputes: item.disputes + 1,
            confirmedByMe: false,
            confirmations: item.confirmedByMe
                ? max(1, item.confirmations - 1)
                : item.confirmations,
          );

    list[index] = updated;
    _cache = list;
    await OutageService.saveReports(_cache);
    return updated;
  }

  @override
  Future<OutageReport?> updateStatus(int reportId, OutageStatus status) async {
    final list = List<OutageReport>.from(_ensureLoaded());
    final index = list.indexWhere((r) => r.id == reportId);
    if (index == -1) return null;

    final updated = list[index].copyWith(status: status);
    list[index] = updated;
    _cache = list;
    await OutageService.saveReports(_cache);
    return updated;
  }

  @override
  Future<List<ZoneInfo>> fetchZones() async {
    return OutageService.zones;
  }

  @override
  Future<String> loadCurrentZone() async {
    return OutageService.loadCurrentZone();
  }

  @override
  Future<void> saveCurrentZone(String zone) async {
    await OutageService.saveCurrentZone(zone);
  }
}
