import 'package:flutter_reactive/flutter_reactive.dart';
import 'package:latlong2/latlong.dart';

import '../models/outage_report.dart';
import '../models/zone_status.dart';
import '../repositories/mock_outage_repository.dart';
import '../repositories/outage_repository.dart';
import '../services/outage_service.dart';

class OutageStore extends ReactiveDependency {
  static OutageStore get instance => OutageStore().dep;

  OutageRepository get _repository => ReactiveDependency.has<OutageRepository>()
      ? ReactiveDependency.of<OutageRepository>()
      : ReactiveDependency.inject<OutageRepository>(MockOutageRepository());

  final reports = <OutageReport>[].rxNonStrict;
  final zones = List<ZoneInfo>.from(OutageService.zones).rxNonStrict;
  final isLoading = false.rx;
  final currentFilter = OutageFilter.all.rx;
  final currentZone = OutageService.zones.first.name.rx;
  final selectedMarkerId = ReactiveN<int>();
  final currentSort = OutageSort.recency.rx;
  final currentZoneFilter = ZoneFilter.all.rx;
  final userLocation = ReactiveN<LatLng>();
  final isLocating = false.rx;
  final mapFocusTarget = ReactiveN<LatLng>(null, false);

  @override
  void onCreate() {
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    isLoading.set(true);
    try {
      final fetchedZones = await _repository.fetchZones();
      final fetchedReports = await _repository.fetchReports();
      final savedZone = await _repository.loadCurrentZone();

      zones.set(fetchedZones);
      reports.set(fetchedReports);
      currentZone.set(savedZone);
    } finally {
      isLoading.set(false);
    }
  }

  ZoneInfo get currentZoneInfo {
    final list = zones.value;
    return list.firstWhere(
      (z) => z.name == currentZone.value,
      orElse: () => OutageService.zoneByName(currentZone.value),
    );
  }

  LatLng get activeUserLocation =>
      userLocation.value ?? currentZoneInfo.location;

  List<OutageReport> get filteredReports {
    final filter = currentFilter.value;
    final list = reports.value;
    if (filter == OutageFilter.all) return list;
    final target = filter == OutageFilter.eau
        ? OutageType.eau
        : OutageType.electricite;
    return list.where((r) => r.type == target).toList();
  }

  List<OutageReport> get sortedFilteredReports {
    final list = List<OutageReport>.from(filteredReports);
    switch (currentSort.value) {
      case OutageSort.recency:
        return list;
      case OutageSort.confirmations:
        list.sort((a, b) => b.confirmations.compareTo(a.confirmations));
        return list;
      case OutageSort.status:
        list.sort((a, b) {
          final statusCmp = (a.isOngoing ? 0 : 1).compareTo(b.isOngoing ? 0 : 1);
          if (statusCmp != 0) return statusCmp;
          return b.confirmations.compareTo(a.confirmations);
        });
        return list;
    }
  }

  int get ongoingCount => reports.value.where((r) => r.isOngoing).length;

  int get resolvedCount => reports.value.where((r) => r.isResolved).length;

  OutageReport? get selectedReport {
    final id = selectedMarkerId.value;
    if (id == null) return null;
    for (final r in reports.value) {
      if (r.id == id) return r;
    }
    return null;
  }

  OutageReport? reportById(int id) {
    for (final r in reports.value) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<ZoneStatus> get allZoneStats {
    final list = reports.value;
    return zones.value.map((zone) {
      final active = list
          .where((r) => r.zone == zone.name && r.isOngoing)
          .toList();
      final resolved = list
          .where((r) => r.zone == zone.name && r.isResolved)
          .toList();
      return ZoneStatus(
        info: zone,
        activeCuts: active,
        resolvedCuts: resolved,
      );
    }).toList();
  }

  List<ZoneStatus> get filteredZoneStats {
    final filter = currentZoneFilter.value;
    return allZoneStats.where((stat) {
      return switch (filter) {
        ZoneFilter.all => true,
        ZoneFilter.disturbed => stat.hasCuts,
        ZoneFilter.normal => !stat.hasCuts,
      };
    }).toList();
  }

  int get disturbedZonesCount => allZoneStats.where((s) => s.hasCuts).length;

  int get activeCutsInZonesCount =>
      allZoneStats.fold(0, (acc, s) => acc + s.activeCuts.length);

  List<OutageReport> get myContributions =>
      reports.value.where((r) => r.isMine || r.confirmedByMe).toList();
}
