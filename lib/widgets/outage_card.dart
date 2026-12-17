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
              Svg(report.svgIcon, size: 16.sf, color: white)
                  .center()
                  .container(
                    width: 36.sr,
                    height: 36.sr,
                    color: AppTheme.forestGreen,
                    borderRadius: 12.autoCircular,
                  ),
              [
                [
                  report.zone
                      .styledText(
                        TS.w600.size(13.sf).col(AppTheme.forestGreen),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                      .flexible(),
                  if (report.isMine)
                    'Vous'
                        .styledText(TS.w500.size(9.sf).col(white))
                        .withPadding(horizontal: 6.sx, vertical: 2.sy)
                        .container(
                          color: AppTheme.forestGreen,
                          borderRadius: 4.autoCircular,
                        ),
                ].row(spacing: 6.sx, crossAxisAlignment: .center),
                2.autoGap,
                [
                  report.typeLabel.styledText(
                    TS.w500.size(11.sf).col(AppTheme.slate),
                  ),
                  '•'.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
                  StatusBadge.fromStatus(report.status),
                ].row(spacing: 6.sx, crossAxisAlignment: .center),
              ].column(crossAxisAlignment: .start).expanded(),
            ].row(spacing: 10.sx, crossAxisAlignment: .center).expanded(),
            report.timeAgo.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
          ].row(
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .start,
            spacing: 8.sx,
          ),
          if (report.note.isNotEmpty) ...[
            8.autoGap,
            report.note.styledText(
              TS.w400.size(12.sf).col(AppTheme.slate).withHeight(1.45),
            ),
          ],
          12.autoGap,
          shrink.container(
            height: 1,
            color: AppTheme.line.withValues(alpha: 0.7),
          ),
          10.autoGap,
          [
            [
              shrink.container(
                width: 6.sr,
                height: 6.sr,
                color: AppTheme.alertRed,
                shape: BoxShape.circle,
              ),
              Text.rich(
                TextSpan(
                  style: TS.w400.size(11.sf).col(AppTheme.slate),
                  children: [
                    const TextSpan(text: 'Confirmé par '),
                    TextSpan(
                      text: '${report.confirmations}',
                      style: TS.w700.size(11.sf).col(AppTheme.forestGreen),
                    ),
                    TextSpan(
                      text: report.confirmations > 1
                          ? ' personnes'
                          : ' personne',
                    ),
                  ],
                ),
              ),
            ].row(spacing: 6.sx, crossAxisAlignment: .center).expanded(),
            [
                  Svg(
                    'check',
                    size: 14.sf,
                    color: report.confirmedByMe ? white : AppTheme.forestGreen,
                  ),
                  (report.confirmedByMe ? 'Confirmé' : 'Moi aussi').styledText(
                    TS.w600
                        .size(11.sf)
                        .col(
                          report.confirmedByMe ? white : AppTheme.forestGreen,
                        ),
                  ),
                ]
                .row(mainAxisSize: .min, spacing: 5.sx, crossAxisAlignment: .center)
                .withPadding(horizontal: 12.sx, vertical: 6.sy)
                .fastBox(
                  color: report.confirmedByMe ? AppTheme.forestGreen : white,
                  borderRadius: 12.autoCircular,
                  border: Border.all(
                    color: report.confirmedByMe
                        ? AppTheme.forestGreen
                        : AppTheme.line,
                  ),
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
        .withPadding(all: 14.sr)
        .container(
          color: AppTheme.surfaceTint.withValues(alpha: 0.65),
          borderRadius: 16.autoCircular,
          border: Border.all(color: AppTheme.line),
        )
        .onTap(onTap);
  }
}
