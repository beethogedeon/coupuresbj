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
    final safeTop = context.padding.top;

    return Rxb(() {
      final zone = outageStore.currentZone.value;
      final enabled = alertStore.alertsEnabled.value;
      final threshold = alertStore.alertThreshold.value;
      final thresholdDesc = alertStore.thresholdDescription;
      final contributions = outageStore.myContributions;

      return [
        'Mes alertes'.styledText(TS.w700.size(22.sf).col(AppTheme.inkBlack)),
        2.autoGap,
        'Notifications et suivi de vos signalements'.styledText(
          TS.w400.size(12.sf).col(AppTheme.slate),
        ),
        18.autoGap,
        [
              [
                [
                  'Alertes pour $zone'.styledText(
                    TS.w700.size(14.sf).col(AppTheme.inkBlack),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  3.autoGap,
                  thresholdDesc.styledText(
                    TS.w400.size(12.sf).col(AppTheme.slate),
                  ),
                ].column(crossAxisAlignment: .start).expanded(),
                _AlertToggle(
                  value: enabled,
                  onTap: () => alertController.toggleAlerts(),
                ),
              ].row(
                mainAxisAlignment: .spaceBetween,
                crossAxisAlignment: .center,
                spacing: 12.sx,
              ),
              14.autoGap,
              shrink.container(height: 1, color: AppTheme.line),
              12.autoGap,
              [
                "Seuil d'alerte".styledText(
                  TS.w500.size(12.sf).col(AppTheme.slate),
                ),
                [1, 3, 5]
                    .map(
                      (count) => _ThresholdPill(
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
              borderRadius: 24.autoCircular,
              border: Border.all(color: AppTheme.line),
            ),
        22.autoGap,
        [
          'Vos contributions'.styledText(
            TS.w700.size(15.sf).col(AppTheme.inkBlack),
          ),
          '${contributions.length}'.styledText(
            TS.w600.size(12.sf).col(AppTheme.ash),
          ),
        ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center),
        10.autoGap,
        if (contributions.isEmpty)
          [
                "Aucune contribution aujourd'hui".styledText(
                  TS.w600.size(13.sf).col(AppTheme.inkBlack),
                  align: TextAlign.center,
                ),
                4.autoGap,
                'Signalez ou confirmez une coupure pour la suivre ici.'
                    .styledText(
                      TS.w400.size(11.sf).col(AppTheme.ash),
                      align: TextAlign.center,
                    ),
              ]
              .column(mainAxisSize: .min)
              .withPadding(all: 20.sr)
              .container(
                color: AppTheme.neutralSurface,
                borderRadius: 22.autoCircular,
              )
        else
          ...contributions.map(
            (item) => _ContributionCard(
              item: item,
              onTap: () => context.goTo(ReportDetailView(reportId: item.id)),
              onResolveTap: () => outageController.markResolved(item.id),
            ).withPadding(bottom: 10.sy),
          ),
      ]
          .column(crossAxisAlignment: .stretch)
          .withPadding(
            top: safeTop + 14.sy,
            left: 16.sx,
            right: 16.sx,
            bottom: 108.sy,
          )
          .scrollable()
          .container(color: white);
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
          width: 44.sx,
          height: 24.sy,
          color: value ? AppTheme.inkBlack : const Color(0xFFE5E7EB),
          borderRadius: 100.autoCircular,
        )
        .onTap(onTap);
  }
}

class _ThresholdPill extends StatelessWidget {
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _ThresholdPill({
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
              .col(selected ? white : AppTheme.inkBlack),
        )
        .withPadding(horizontal: 11.sx, vertical: 6.sy)
        .fastBox(
          color: selected ? AppTheme.inkBlack : AppTheme.neutralSurface,
          borderRadius: 100.autoCircular,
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
              item.zone.styledText(
                TS.w700.size(14.sf).col(AppTheme.inkBlack),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              3.autoGap,
              '${item.typeLabel} • ${item.isMine ? 'Signalé par vous' : 'Confirmé par vous'} • ${item.timeAgo}'
                  .styledText(
                    TS.w400.size(11.sf).col(AppTheme.ash),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            ].column(crossAxisAlignment: .start).expanded(),
            StatusBadge.fromStatus(item.status),
          ].row(
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .start,
            spacing: 8.sx,
          ),
          10.autoGap,
          shrink.container(height: 1, color: AppTheme.line),
          8.autoGap,
          [
            '${item.confirmations} confirmation(s)'.styledText(
              TS.w500.size(11.sf).col(AppTheme.slate),
            ),
            if (item.isMine && item.isOngoing)
              'Marquer résolu'
                  .styledText(TS.w600.size(11.sf).col(AppTheme.inkBlack))
                  .withPadding(horizontal: 12.sx, vertical: 6.sy)
                  .container(
                    color: AppTheme.neutralSurface,
                    borderRadius: 100.autoCircular,
                  )
                  .onTap(onResolveTap)
                  .fastPressable(),
          ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center),
        ]
        .column(crossAxisAlignment: .stretch)
        .withPadding(all: 16.sr)
        .container(
          color: white,
          borderRadius: 24.autoCircular,
          border: Border.all(color: AppTheme.line),
        )
        .onTap(onTap);
  }
}
