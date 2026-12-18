import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/widgets/status_badge.dart';

class OutageCard extends StatelessWidget {
  final OutageReport report;
  final VoidCallback onTap;
  final VoidCallback onConfirmTap;

  const OutageCard({
    super.key,
    required this.report,
    required this.onTap,
    required this.onConfirmTap,
  });

  @override
  Widget build(BuildContext context) {
    return [
          [
            [
              report.zone
                  .styledText(
                    TS.w700.size(13.sf).col(AppTheme.inkBlack),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                  .flexible(),
              if (report.isMine)
                '• Vous'.styledText(TS.w500.size(11.sf).col(AppTheme.ash)),
            ].row(spacing: 5.sx, crossAxisAlignment: .center).expanded(),
            report.timeAgo.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
          ].row(
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .center,
            spacing: 8.sx,
          ),
          3.autoGap,
          [
            report.typeLabel.styledText(
              TS.w500.size(11.sf).col(AppTheme.slate),
            ),
            '•'.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
            StatusBadge.fromStatus(report.status),
          ].row(spacing: 5.sx, crossAxisAlignment: .center),
          if (report.note.isNotEmpty) ...[
            6.autoGap,
            report.note.styledText(
              TS.w400.size(12.sf).col(AppTheme.slate).withHeight(1.3),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          8.autoGap,
          [
            Text.rich(
              TextSpan(
                style: TS.w400.size(11.sf).col(AppTheme.ash),
                children: [
                  TextSpan(
                    text: '${report.confirmations}',
                    style: TS.w700.size(11.sf).col(AppTheme.inkBlack),
                  ),
                  TextSpan(
                    text: report.confirmations > 1
                        ? ' confirmations'
                        : ' confirmation',
                  ),
                ],
              ),
            ).expanded(),
            (report.confirmedByMe ? 'Confirmé' : 'Moi aussi')
                .styledText(
                  TS.w600
                      .size(11.sf)
                      .col(report.confirmedByMe ? white : AppTheme.inkBlack),
                )
                .withPadding(horizontal: 11.sx, vertical: 5.sy)
                .fastBox(
                  color: report.confirmedByMe
                      ? AppTheme.inkBlack
                      : AppTheme.neutralSurface,
                  borderRadius: 100.autoCircular,
                )
                .onTap(onConfirmTap)
                .fastPressable(),
          ].row(
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .center,
            spacing: 8.sx,
          ),
        ]
        .column(crossAxisAlignment: .stretch)
        .withPadding(horizontal: 13.sx, vertical: 10.sy)
        .container(
          color: white,
          borderRadius: 18.autoCircular,
          border: Border.all(color: AppTheme.line),
        )
        .onTap(onTap);
  }
}
