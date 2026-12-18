import 'dart:math';

import 'package:flutter_reactive/flutter_reactive.dart';

import '../models/outage_report.dart';
import '../models/zone_status.dart';
import '../services/location_service.dart';
import '../services/outage_service.dart';
import '../stores/outage_store.dart';
import 'alert_controller.dart';

class OutageController extends ReactiveDependency {
  static OutageController get instance => OutageController().dep;

  OutageStore get _store => OutageStore.instance;
  AlertController get _alerts => AlertController.instance;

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
    await OutageService.saveCurrentZone(zoneName);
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
        await OutageService.saveCurrentZone(nearest.name);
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

  void toggleConfirm(int id) {
    final list = List<OutageReport>.from(_store.reports.value);
    final index = list.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final item = list[index];
    if (item.confirmedByMe) {
      list[index] = item.copyWith(
        confirmedByMe: false,
        confirmations: max(1, item.confirmations - 1),
      );
    } else {
      list[index] = item.copyWith(
        confirmedByMe: true,
        confirmations: item.confirmations + 1,
        disputedByMe: false,
        disputes: item.disputedByMe ? max(0, item.disputes - 1) : item.disputes,
      );
      _alerts.showSuccess('Merci ! Votre confirmation aide le quartier.');
    }

    _store.reports.set(list);
    OutageService.saveReports(list);
  }

  void toggleDispute(int id) {
    final list = List<OutageReport>.from(_store.reports.value);
    final index = list.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final item = list[index];
    if (item.disputedByMe) {
      list[index] = item.copyWith(
        disputedByMe: false,
        disputes: max(0, item.disputes - 1),
      );
    } else {
      list[index] = item.copyWith(
        disputedByMe: true,
        disputes: item.disputes + 1,
        confirmedByMe: false,
        confirmations: item.confirmedByMe
            ? max(1, item.confirmations - 1)
            : item.confirmations,
      );
      _alerts.showInfo('Merci ! Votre retour aide à suivre le rétablissement.');
    }

    _store.reports.set(list);
    OutageService.saveReports(list);
  }

  void markResolved(int id) {
    final list = List<OutageReport>.from(_store.reports.value);
    final index = list.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final item = list[index];
    list[index] = item.copyWith(status: OutageStatus.resolved);
    _store.reports.set(list);
    OutageService.saveReports(list);
    _alerts.showSuccess('${item.restoredWord} — signalement résolu.');
  }

  void reopenReport(int id) {
    final list = List<OutageReport>.from(_store.reports.value);
    final index = list.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final item = list[index];
    list[index] = item.copyWith(status: OutageStatus.ongoing);
    _store.reports.set(list);
    OutageService.saveReports(list);
    _alerts.showInfo('Signalement réouvert : coupure en cours.');
  }

  void keepOngoing() {
    _alerts.showInfo('Statut maintenu : coupure toujours en cours.');
  }

  OutageReport addReport({
    required OutageType type,
    required String zone,
    required String note,
  }) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');

    final zoneInfo = OutageService.zoneByName(zone);
    final coords = zone == _store.currentZone.value &&
            _store.userLocation.value != null
        ? _store.userLocation.value!
        : OutageService.jitteredLocation(zoneInfo);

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
      lat: coords.latitude,
      lng: coords.longitude,
    );

    final list = [report, ..._store.reports.value];
    _store.reports.set(list);
    _store.selectedMarkerId.set(report.id);
    _store.mapFocusTarget.set(report.location);
    OutageService.saveReports(list);
    _alerts.showSuccess('Signalement publié en direct sur la carte.');
    return report;
  }
}
