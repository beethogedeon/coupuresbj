import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/alert_controller.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/alert_store.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/views/report_detail_view.dart';
import 'package:coupurebj/widgets/status_badge.dart';

class AlertsView extends StatelessWidget {
  const AlertsView({super.key});

  @override
  Widget build(BuildContext context) {
    final outageStore = OutageStore.instance;
    final outageController = OutageController.instance;
    final alertStore = AlertStore.instance;
    final alertController = AlertController.instance;

    return Rxb(() {
      final zone = outageStore.currentZone.value;
      final enabled = alertStore.alertsEnabled.value;
      final threshold = alertStore.alertThreshold.value;
      final thresholdDesc = alertStore.thresholdDescription;
      final contributions = outageStore.myContributions;

      return [
            'Mes alertes'.styledText(
              TS.w700.size(16.sf).col(AppTheme.forestGreen),
            ),
            2.autoGap,
            'Notifications et suivi de vos signalements'.styledText(
              TS.w400.size(12.sf).col(AppTheme.slate),
            ),
            14.autoGap,
            [
                  [
                    [
                      Svg('bell', size: 17.sf, color: white)
                          .center()
                          .container(
                            width: 36.sr,
                            height: 36.sr,
                            color: AppTheme.forestGreen,
                            borderRadius: 12.autoCircular,
                          ),
                      [
                        'Alertes pour $zone'.styledText(
                          TS.w600.size(13.sf).col(AppTheme.forestGreen),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        2.autoGap,
                        thresholdDesc.styledText(
                          TS.w400.size(11.sf).col(AppTheme.slate),
                        ),
                      ].column(crossAxisAlignment: .start).expanded(),
                    ].row(spacing: 10.sx, crossAxisAlignment: .center).expanded(),
                    _AlertToggle(
                      value: enabled,
                      onTap: () => alertController.toggleAlerts(),
                    ),
                  ].row(
                    mainAxisAlignment: .spaceBetween,
                    crossAxisAlignment: .center,
                    spacing: 10.sx,
                  ),
                  14.autoGap,
                  shrink.container(
                    height: 1,
                    color: AppTheme.line.withValues(alpha: 0.7),
                  ),
                  12.autoGap,
                  [
                    "Seuil d'alerte".styledText(
                      TS.w500.size(11.sf).col(AppTheme.slate),
                    ),
                    [1, 3, 5]
                        .map(
                          (count) => _ThresholdChip(
                            count: count,
                            selected: threshold == count,
                            onTap: () => alertController.setThreshold(count),
                          ),
                        )
                        .toList()
                        .row(spacing: 6.sx),
                  ].row(
                    mainAxisAlignment: .spaceBetween,
                    crossAxisAlignment: .center,
                  ),
                ]
                .column(crossAxisAlignment: .stretch)
                .withPadding(all: 16.sr)
                .container(
                  color: white,
                  borderRadius: 16.autoCircular,
                  border: Border.all(color: AppTheme.line),
                ),
            16.autoGap,
            [
              'VOS CONTRIBUTIONS RÉCENTES'.styledText(
                TS.w600.size(12.sf).col(AppTheme.slate).spaceLetter(0.7),
              ),
              '${contributions.length}'
                  .styledText(TS.w600.size(11.sf).col(AppTheme.forestGreen))
                  .withPadding(horizontal: 8.sx, vertical: 2.sy)
                  .container(
                    color: white,
                    borderRadius: 6.autoCircular,
                    border: Border.all(color: AppTheme.line),
                  ),
            ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center),
            10.autoGap,
            if (contributions.isEmpty)
              [
                    "Aucune contribution aujourd'hui".styledText(
                      TS.w500.size(13.sf).col(AppTheme.forestGreen),
                      align: TextAlign.center,
                    ),
                    4.autoGap,
                    'Signalez ou confirmez une coupure pour suivre son évolution ici.'
                        .styledText(
                          TS.w400.size(11.sf).col(AppTheme.ash),
                          align: TextAlign.center,
                        ),
                  ]
                  .column(mainAxisSize: .min)
                  .withPadding(all: 20.sr)
                  .container(
                    color: white,
                    borderRadius: 16.autoCircular,
                    border: Border.all(color: AppTheme.line),
                  )
            else
              ...contributions.mapIndexed((i, item) {
                return _ContributionCard(
                  item: item,
                  onTap: () =>
                      context.goTo(ReportDetailView(reportId: item.id)),
                  onResolveTap: () => outageController.markResolved(item.id),
                )
                    .fastSlideIn(
                      direction: FastSlideDirection.fromBottom,
                      distance: 0.06,
                      delay: (i * 40).ms,
                      duration: 240.ms,
                    )
                    .withPadding(bottom: 10.sy);
              }),
          ]
          .column(crossAxisAlignment: .stretch)
          .withPadding(horizontal: 16.sx, top: 14.sy, bottom: 24.sy)
          .scrollable()
          .container(color: AppTheme.surfaceTint);
    });
  }
}

class _AlertToggle extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;

  const _AlertToggle({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return shrink
        .container(
          width: 18.sr,
          height: 18.sr,
          color: white,
          shape: BoxShape.circle,
        )
        .align(value ? Alignment.centerRight : Alignment.centerLeft)
        .withPadding(all: 3.sr)
        .fastBox(
          width: 42.sx,
          height: 24.sy,
          color: value ? AppTheme.forestGreen : const Color(0xFFE5E7EB),
          borderRadius: 100.autoCircular,
        )
        .onTap(onTap);
  }
}

class _ThresholdChip extends StatelessWidget {
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _ThresholdChip({
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return '$count ${count > 1 ? 'voisins' : 'voisin'}'
        .styledText(
          (selected ? TS.w600 : TS.w500)
              .size(11.sf)
              .col(selected ? white : AppTheme.slate),
        )
        .withPadding(horizontal: 10.sx, vertical: 5.sy)
        .fastBox(
          color: selected ? AppTheme.forestGreen : AppTheme.surfaceTint,
          borderRadius: 8.autoCircular,
          border: Border.all(
            color: selected ? AppTheme.forestGreen : AppTheme.line,
          ),
        )
        .onTap(onTap)
        .fastPressable();
  }
}

class _ContributionCard extends StatelessWidget {
  final OutageReport item;
  final VoidCallback onTap;
  final VoidCallback onResolveTap;

  const _ContributionCard({
    required this.item,
    required this.onTap,
    required this.onResolveTap,
  });

  @override
  Widget build(BuildContext context) {
    return [
          [
            [
              Svg(item.svgIcon, size: 15.sf, color: white)
                  .center()
                  .container(
                    width: 34.sr,
                    height: 34.sr,
                    color: AppTheme.forestGreen,
                    borderRadius: 12.autoCircular,
                  ),
              [
                item.zone.styledText(
                  TS.w600.size(13.sf).col(AppTheme.forestGreen),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                2.autoGap,
                '${item.typeLabel} • ${item.isMine ? 'Signalé par vous' : 'Confirmé par vous'} • ${item.timeAgo}'
                    .styledText(
                      TS.w400.size(11.sf).col(AppTheme.ash),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              ].column(crossAxisAlignment: .start).expanded(),
            ].row(spacing: 10.sx, crossAxisAlignment: .center).expanded(),
            StatusBadge.fromStatus(item.status),
          ].row(
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .center,
            spacing: 8.sx,
          ),
          10.autoGap,
          shrink.container(
            height: 1,
            color: AppTheme.line.withValues(alpha: 0.6),
          ),
          8.autoGap,
          [
            '${item.confirmations} confirmation(s)'.styledText(
              TS.w500.size(11.sf).col(AppTheme.slate),
            ),
            if (item.isMine && item.isOngoing)
              'Marquer résolu'
                  .styledText(TS.w500.size(11.sf).col(AppTheme.forestGreen))
                  .withPadding(horizontal: 10.sx, vertical: 5.sy)
                  .container(
                    color: AppTheme.surfaceTint,
                    borderRadius: 8.autoCircular,
                    border: Border.all(color: AppTheme.line),
                  )
                  .onTap(onResolveTap)
                  .fastPressable(),
          ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center),
        ]
        .column(crossAxisAlignment: .stretch)
        .withPadding(all: 14.sr)
        .container(
          color: white,
          borderRadius: 16.autoCircular,
          border: Border.all(color: AppTheme.line),
        )
        .onTap(onTap);
  }
}
