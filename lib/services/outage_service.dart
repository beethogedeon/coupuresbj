import 'dart:convert';
import 'dart:math';

import 'package:latlong2/latlong.dart';

import '../models/outage_report.dart';
import '../models/zone_status.dart';
import 'storage_service.dart';

class OutageService {
  static const _reportsKey = 'coupurebj_reports_v1';
  static const _zoneKey = 'coupurebj_current_zone';

  static const List<ZoneInfo> zones = [
    ZoneInfo(
      name: 'Godomey, Togoudo',
      commune: 'Godomey',
      quartier: 'Togoudo',
      lat: 6.3785,
      lng: 2.3455,
    ),
    ZoneInfo(
      name: 'Godomey, Salamey',
      commune: 'Godomey',
      quartier: 'Salamey',
      lat: 6.3712,
      lng: 2.3320,
    ),
    ZoneInfo(
      name: 'Cotonou, Fidjrossè',
      commune: 'Cotonou',
      quartier: 'Fidjrossè',
      lat: 6.3536,
      lng: 2.3694,
    ),
    ZoneInfo(
      name: 'Abomey-Calavi, Zogbadjè',
      commune: 'Abomey-Calavi',
      quartier: 'Zogbadjè',
      lat: 6.4258,
      lng: 2.3422,
    ),
    ZoneInfo(
      name: 'Cotonou, Akpakpa',
      commune: 'Cotonou',
      quartier: 'Akpakpa',
      lat: 6.3654,
      lng: 2.4567,
    ),
    ZoneInfo(
      name: 'Godomey, Fignonhou',
      commune: 'Godomey',
      quartier: 'Fignonhou',
      lat: 6.3840,
      lng: 2.3560,
    ),
  ];

  static ZoneInfo zoneByName(String name) {
    return zones.firstWhere(
      (z) => z.name == name,
      orElse: () => zones.first,
    );
  }

  static ZoneInfo nearestZone(LatLng point) {
    const distance = Distance();
    ZoneInfo nearest = zones.first;
    double best = double.infinity;

    for (final zone in zones) {
      final d = distance.as(LengthUnit.Meter, point, zone.location);
      if (d < best) {
        best = d;
        nearest = zone;
      }
    }
    return nearest;
  }

  static List<OutageReport> seedReports() {
    return const [
      OutageReport(
        id: 1,
        type: OutageType.electricite,
        status: OutageStatus.ongoing,
        zone: 'Godomey, Togoudo',
        timeAgo: 'Il y a 12 min',
        exactTime: '22:27',
        note: 'Coupure franche dans toute la von après la pharmacie.',
        confirmations: 8,
        disputes: 0,
        confirmedByMe: false,
        disputedByMe: false,
        isMine: false,
        lat: 6.3792,
        lng: 2.3442,
      ),
      OutageReport(
        id: 2,
        type: OutageType.eau,
        status: OutageStatus.ongoing,
        zone: 'Godomey, Salamey',
        timeAgo: 'Il y a 34 min',
        exactTime: '22:05',
        note: 'Plus de pression aux robinets SONEB depuis ce soir.',
        confirmations: 5,
        disputes: 1,
        confirmedByMe: true,
        disputedByMe: false,
        isMine: false,
        lat: 6.3712,
        lng: 2.3320,
      ),
      OutageReport(
        id: 3,
        type: OutageType.electricite,
        status: OutageStatus.ongoing,
        zone: 'Cotonou, Fidjrossè',
        timeAgo: 'Il y a 51 min',
        exactTime: '21:48',
        note: 'Délestage du côté de Jacquot / pavés.',
        confirmations: 14,
        disputes: 0,
        confirmedByMe: false,
        disputedByMe: false,
        isMine: false,
        lat: 6.3536,
        lng: 2.3694,
      ),
      OutageReport(
        id: 4,
        type: OutageType.electricite,
        status: OutageStatus.resolved,
        zone: 'Abomey-Calavi, Zogbadjè',
        timeAgo: 'Il y a 2 h',
        exactTime: '20:30',
        note: 'Courant rétabli après intervention dans le secteur.',
        confirmations: 6,
        disputes: 0,
        confirmedByMe: false,
        disputedByMe: false,
        isMine: false,
        lat: 6.4258,
        lng: 2.3422,
      ),
    ];
  }

  static List<OutageReport> loadReports() {
    final raw = StorageService.getString(_reportsKey);
    if (raw == null || raw.isEmpty) return seedReports();
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => OutageReport.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return seedReports();
    }
  }

  static Future<void> saveReports(List<OutageReport> reports) async {
    final raw = jsonEncode(reports.map((e) => e.toJson()).toList());
    await StorageService.setString(_reportsKey, raw);
  }

  static String loadCurrentZone() {
    return StorageService.getString(_zoneKey) ?? zones.first.name;
  }

  static Future<void> saveCurrentZone(String zone) async {
    await StorageService.setString(_zoneKey, zone);
  }

  static LatLng jitteredLocation(ZoneInfo zone) {
    final rng = Random();
    final dLat = (rng.nextDouble() - 0.5) * 0.004;
    final dLng = (rng.nextDouble() - 0.5) * 0.004;
    return LatLng(zone.lat + dLat, zone.lng + dLng);
  }
}
