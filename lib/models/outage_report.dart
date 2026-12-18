import 'package:latlong2/latlong.dart';

enum OutageType { electricite, eau }

enum OutageStatus { ongoing, resolved }

enum OutageFilter { all, electricite, eau }

enum OutageSort { recency, confirmations, status }

class OutageReport {
  final int id;
  final OutageType type;
  final OutageStatus status;
  final String zone;
  final String timeAgo;
  final String exactTime;
  final String note;
  final int confirmations;
  final int disputes;
  final bool confirmedByMe;
  final bool disputedByMe;
  final bool isMine;
  final double lat;
  final double lng;

  const OutageReport({
    required this.id,
    required this.type,
    required this.status,
    required this.zone,
    required this.timeAgo,
    required this.exactTime,
    required this.note,
    required this.confirmations,
    this.disputes = 0,
    this.confirmedByMe = false,
    this.disputedByMe = false,
    this.isMine = false,
    required this.lat,
    required this.lng,
  });

  LatLng get location => LatLng(lat, lng);

  String get typeLabel => type == OutageType.eau ? 'Eau' : 'Électricité';

  String get providerLabel => type == OutageType.eau ? 'SONEB' : 'SBEE';

  String get svgIcon => type == OutageType.eau ? 'droplet' : 'bolt';

  bool get isOngoing => status == OutageStatus.ongoing;

  bool get isResolved => status == OutageStatus.resolved;

  String get restoredWord =>
      type == OutageType.eau ? "L'eau est revenue" : 'Le courant est revenu';

  String get stillCutWord =>
      type == OutageType.eau ? "Toujours pas d'eau" : 'Toujours pas de courant';

  OutageReport copyWith({
    int? id,
    OutageType? type,
    OutageStatus? status,
    String? zone,
    String? timeAgo,
    String? exactTime,
    String? note,
    int? confirmations,
    int? disputes,
    bool? confirmedByMe,
    bool? disputedByMe,
    bool? isMine,
    double? lat,
    double? lng,
  }) {
    return OutageReport(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      zone: zone ?? this.zone,
      timeAgo: timeAgo ?? this.timeAgo,
      exactTime: exactTime ?? this.exactTime,
      note: note ?? this.note,
      confirmations: confirmations ?? this.confirmations,
      disputes: disputes ?? this.disputes,
      confirmedByMe: confirmedByMe ?? this.confirmedByMe,
      disputedByMe: disputedByMe ?? this.disputedByMe,
      isMine: isMine ?? this.isMine,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'status': status.name,
    'zone': zone,
    'timeAgo': timeAgo,
    'exactTime': exactTime,
    'note': note,
    'confirmations': confirmations,
    'disputes': disputes,
    'confirmedByMe': confirmedByMe,
    'disputedByMe': disputedByMe,
    'isMine': isMine,
    'lat': lat,
    'lng': lng,
  };

  factory OutageReport.fromJson(Map<String, dynamic> json) {
    return OutageReport(
      id: json['id'] as int,
      type: OutageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => OutageType.electricite,
      ),
      status: OutageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OutageStatus.ongoing,
      ),
      zone: json['zone'] as String,
      timeAgo: json['timeAgo'] as String? ?? "À l'instant",
      exactTime: json['exactTime'] as String? ?? '--:--',
      note: json['note'] as String? ?? '',
      confirmations: json['confirmations'] as int? ?? 1,
      disputes: json['disputes'] as int? ?? 0,
      confirmedByMe: json['confirmedByMe'] as bool? ?? false,
      disputedByMe: json['disputedByMe'] as bool? ?? false,
      isMine: json['isMine'] as bool? ?? false,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }
}
