import 'package:latlong2/latlong.dart';

import 'outage_report.dart';

enum ZoneFilter { all, disturbed, normal }

class ZoneInfo {
  final String name;
  final String commune;
  final String quartier;
  final double lat;
  final double lng;

  const ZoneInfo({
    required this.name,
    required this.commune,
    required this.quartier,
    required this.lat,
    required this.lng,
  });

  LatLng get location => LatLng(lat, lng);
}

class ZoneStatus {
  final ZoneInfo info;
  final List<OutageReport> activeCuts;
  final List<OutageReport> resolvedCuts;

  const ZoneStatus({
    required this.info,
    required this.activeCuts,
    required this.resolvedCuts,
  });

  List<OutageReport> get allCuts => [...activeCuts, ...resolvedCuts];

  bool get hasCuts => activeCuts.isNotEmpty;
}
