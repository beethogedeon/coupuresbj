import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/models/outage_report.dart';

class StatusBadge extends StatelessWidget {
  final bool isResolved;
  final String? label;

  const StatusBadge({
    super.key,
    required this.isResolved,
    this.label,
  });

  factory StatusBadge.fromStatus(OutageStatus status) {
    return StatusBadge(isResolved: status == OutageStatus.resolved);
  }

  factory StatusBadge.zone({required bool hasCuts}) {
    return StatusBadge(
      isResolved: !hasCuts,
      label: hasCuts ? 'Perturbé' : 'Normal',
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isResolved ? AppTheme.emerald : AppTheme.alertRed;
    final text = label ?? (isResolved ? 'Résolu' : 'En cours');

    return text.styledText(TS.w600.size(11.sf).col(textColor));
  }
}
