import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/models/outage_report.dart';

class StatusBadge extends StatelessWidget {
  final bool isResolved;
  final String? label;
  final bool pill;

  const StatusBadge({
    super.key,
    required this.isResolved,
    this.label,
    this.pill = false,
  });

  factory StatusBadge.fromStatus(OutageStatus status) {
    return StatusBadge(isResolved: status == OutageStatus.resolved);
  }

  factory StatusBadge.zone({required bool hasCuts}) {
    return StatusBadge(
      isResolved: !hasCuts,
      label: hasCuts ? 'Perturbé' : 'Normal',
      pill: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isResolved ? AppTheme.emerald : AppTheme.alertRed;
    final dotColor = isResolved ? AppTheme.emeraldDot : AppTheme.alertRed;
    final text = label ?? (isResolved ? 'Résolu' : 'En cours');

    final content = [
      shrink.container(
        width: 6.sr,
        height: 6.sr,
        color: dotColor,
        shape: BoxShape.circle,
      ),
      text.styledText(TS.w500.size(11.sf).col(textColor)),
    ].row(mainAxisSize: .min, spacing: 5.sx, crossAxisAlignment: .center);

    if (!pill) return content;

    return content
        .withPadding(horizontal: 10.sx, vertical: 4.sy)
        .container(
          color: isResolved ? AppTheme.emeraldBg : AppTheme.alertBg,
          borderRadius: 8.autoCircular,
          border: Border.all(
            color: isResolved ? AppTheme.emeraldBorder : AppTheme.alertBorder,
          ),
        );
  }
}
