import 'package:flutter_reactive/flutter_reactive.dart';

import '../models/outage_report.dart';
import '../models/zone_status.dart';
import '../repositories/mock_outage_repository.dart';
import '../repositories/outage_repository.dart';
import '../services/location_service.dart';
import '../services/outage_service.dart';
import '../stores/outage_store.dart';
import 'alert_controller.dart';

class OutageController extends ReactiveDependency {
  static OutageController get instance => OutageController().dep;

  OutageStore get _store => OutageStore.instance;
  AlertController get _alerts => AlertController.instance;
  OutageRepository get _repository => ReactiveDependency.has<OutageRepository>()
      ? ReactiveDependency.of<OutageRepository>()
      : ReactiveDependency.inject<OutageRepository>(MockOutageRepository());

  Future<void> refresh() => _store.loadInitialData();

  void setFilter(OutageFilter filter) {
    _store.currentFilter.set(filter);
    _store.selectedMarkerId.set(null);
  }

  void toggleSort() {
    final next = switch (_store.currentSort.value) {
      OutageSort.recency => OutageSort.confirmations,
      OutageSort.confirmations => OutageSort.status,
      OutageSort.status => OutageSort.recency,
    };
    _store.currentSort.set(next);
  }

  void setZoneFilter(ZoneFilter filter) {
    _store.currentZoneFilter.set(filter);
  }

  void selectMarker(int id) {
    _store.selectedMarkerId.set(id);
    final report = _store.reportById(id);
    if (report != null) {
      _store.mapFocusTarget.set(report.location);
    }
  }

  void clearMarker() {
    _store.selectedMarkerId.set(null);
  }

  Future<void> setZone(String zoneName) async {
    _store.currentZone.set(zoneName);
    await _repository.saveCurrentZone(zoneName);
    final info = OutageService.zoneByName(zoneName);
    _store.mapFocusTarget.set(info.location);
    _alerts.showInfo('Zone mise à jour : $zoneName');
  }

  Future<void> locateUser({bool updateZone = false, bool silent = false}) async {
    if (_store.isLocating.value) return;
    _store.isLocating.set(true);

    final result = await LocationService.getCurrentLocation();
    _store.isLocating.set(false);

    if (result.hasPosition) {
      final pos = result.position!;
      _store.userLocation.set(pos);
      _store.mapFocusTarget.set(pos);

      if (updateZone) {
        final nearest = OutageService.nearestZone(pos);
        _store.currentZone.set(nearest.name);
        await _repository.saveCurrentZone(nearest.name);
        if (!silent) {
          _alerts.showSuccess('Position détectée : ${nearest.name}');
        }
      } else if (!silent) {
        _alerts.showSuccess('Centré sur votre position GPS');
      }
    } else {
      _store.mapFocusTarget.set(_store.currentZoneInfo.location);
      if (!silent) {
        _alerts.showError(
          result.error ?? 'Impossible de récupérer votre position.',
        );
      }
    }
  }

  void recenterMap() {
    _store.selectedMarkerId.set(null);
    locateUser(updateZone: false, silent: false);
  }

  Future<void> toggleConfirm(int id) async {
    final updated = await _repository.toggleConfirm(id);
    if (updated == null) return;

    _replaceReport(updated);
    if (updated.confirmedByMe) {
      _alerts.showSuccess('Merci ! Votre confirmation aide le quartier.');
    }
  }

  Future<void> toggleDispute(int id) async {
    final updated = await _repository.toggleDispute(id);
    if (updated == null) return;

    _replaceReport(updated);
    if (updated.disputedByMe) {
      _alerts.showInfo('Merci ! Votre retour aide à suivre le rétablissement.');
    }
  }

  Future<void> markResolved(int id) async {
    final updated = await _repository.updateStatus(id, OutageStatus.resolved);
    if (updated == null) return;

    _replaceReport(updated);
    _alerts.showSuccess('${updated.restoredWord} — signalement résolu.');
  }

  Future<void> reopenReport(int id) async {
    final updated = await _repository.updateStatus(id, OutageStatus.ongoing);
    if (updated == null) return;

    _replaceReport(updated);
    _alerts.showInfo('Signalement réouvert : coupure en cours.');
  }

  void keepOngoing() {
    _alerts.showInfo('Statut maintenu : coupure toujours en cours.');
  }

  Future<OutageReport> addReport({
    required OutageType type,
    required String zone,
    required String note,
  }) async {
    final zoneInfo = OutageService.zoneByName(zone);
    final coords = zone == _store.currentZone.value &&
            _store.userLocation.value != null
        ? _store.userLocation.value!
        : OutageService.jitteredLocation(zoneInfo);

    final report = await _repository.createReport(
      type: type,
      zone: zone,
      note: note,
      lat: coords.latitude,
      lng: coords.longitude,
    );

    _store.reports.set([report, ..._store.reports.value]);
    _store.selectedMarkerId.set(report.id);
    _store.mapFocusTarget.set(report.location);
    _alerts.showSuccess('Signalement publié en direct sur la carte.');
    return report;
  }

  void _replaceReport(OutageReport updated) {
    final list = List<OutageReport>.from(_store.reports.value);
    final index = list.indexWhere((r) => r.id == updated.id);
    if (index == -1) return;
    list[index] = updated;
    _store.reports.set(list);
  }
}
