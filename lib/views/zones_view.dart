import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/models/zone_status.dart';
import 'package:coupurebj/services/outage_service.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/views/report_detail_view.dart';
import 'package:coupurebj/widgets/status_badge.dart';

class ZonesView extends StatelessWidget {
  const ZonesView({super.key});

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;

    return Rxb(() {
      final zones = store.filteredZoneStats;
      final disturbedCount = store.disturbedZonesCount;
      final activeCount = store.activeCutsInZonesCount;
      final currentFilter = store.currentZoneFilter.value;
      final currentZone = store.currentZone.value;

      return [
            'État par zone'.styledText(
              TS.w700.size(16.sf).col(AppTheme.forestGreen),
            ),
            2.autoGap,
            'Suivi des coupures autour de Cotonou & Calavi'.styledText(
              TS.w400.size(12.sf).col(AppTheme.slate),
            ),
            14.autoGap,
            [
              _ZoneSummaryCard(
                label: 'Zones perturbées',
                value: disturbedCount,
                suffix: '/ ${OutageService.zones.length} suivies',
                valueColor: AppTheme.forestGreen,
              ).expanded(),
              _ZoneSummaryCard(
                label: 'Coupures en cours',
                value: activeCount,
                suffix: 'actives',
                valueColor: AppTheme.alertRed,
              ).expanded(),
            ].row(spacing: 10.sx),
            14.autoGap,
            [
              _ZoneFilterChip(
                label: 'Toutes',
                selected: currentFilter == ZoneFilter.all,
                onTap: () => controller.setZoneFilter(ZoneFilter.all),
              ),
              _ZoneFilterChip(
                label: 'Perturbées',
                selected: currentFilter == ZoneFilter.disturbed,
                onTap: () => controller.setZoneFilter(ZoneFilter.disturbed),
              ),
              _ZoneFilterChip(
                label: 'Normales',
                selected: currentFilter == ZoneFilter.normal,
                onTap: () => controller.setZoneFilter(ZoneFilter.normal),
              ),
            ].row(spacing: 8.sx),
            12.autoGap,
            if (zones.isEmpty)
              'Aucune zone pour ce filtre.'
                  .styledText(
                    TS.w400.size(12.sf).col(AppTheme.ash),
                    align: TextAlign.center,
                  )
                  .withPadding(all: 16.sr)
                  .container(
                    color: white,
                    borderRadius: 16.autoCircular,
                    border: Border.all(color: AppTheme.line),
                  )
            else
              ...zones.mapIndexed((i, stat) {
                return _ZoneCard(
                  stat: stat,
                  isMyZone: stat.info.name == currentZone,
                  onCutTap: (cut) =>
                      context.goTo(ReportDetailView(reportId: cut.id)),
                )
                    .fastSlideIn(
                      direction: FastSlideDirection.fromBottom,
                      distance: 0.06,
                      delay: (i * 35).ms,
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

class _ZoneSummaryCard extends StatelessWidget {
  final String label;
  final int value;
  final String suffix;
  final Color valueColor;

  const _ZoneSummaryCard({
    required this.label,
    required this.value,
    required this.suffix,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return [
          label.styledText(TS.w400.size(11.sf).col(AppTheme.slate)),
          4.autoGap,
          [
            FastCounter(
              value: value,
              style: TS.w700.size(20.sf).col(valueColor),
            ),
            suffix.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
          ].row(
            spacing: 5.sx,
            crossAxisAlignment: .end,
          ),
        ]
        .column(crossAxisAlignment: .start)
        .withPadding(all: 12.sr)
        .container(
          color: white,
          borderRadius: 16.autoCircular,
          border: Border.all(color: AppTheme.line),
        );
  }
}

class _ZoneFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ZoneFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return label
        .styledText(
          (selected ? TS.w600 : TS.w500)
              .size(11.sf)
              .col(selected ? white : AppTheme.slate),
        )
        .withPadding(horizontal: 12.sx, vertical: 7.sy)
        .fastBox(
          color: selected ? AppTheme.forestGreen : white,
          borderRadius: 12.autoCircular,
          border: Border.all(
            color: selected ? AppTheme.forestGreen : AppTheme.line,
          ),
        )
        .onTap(onTap)
        .fastPressable();
  }
}

class _ZoneCard extends StatelessWidget {
  final ZoneStatus stat;
  final bool isMyZone;
  final void Function(OutageReport) onCutTap;

  const _ZoneCard({
    required this.stat,
    required this.isMyZone,
    required this.onCutTap,
  });

  @override
  Widget build(BuildContext context) {
    return [
          [
            [
              Svg(
                    'location_pin',
                    size: 16.sf,
                    color: stat.hasCuts ? white : AppTheme.slate,
                  )
                  .center()
                  .container(
                    width: 36.sr,
                    height: 36.sr,
                    color: stat.hasCuts
                        ? AppTheme.forestGreen
                        : AppTheme.surfaceTint,
                    borderRadius: 12.autoCircular,
                    border: stat.hasCuts
                        ? null
                        : Border.all(color: AppTheme.line),
                  ),
              [
                [
                  stat.info.quartier.styledText(
                    TS.w600.size(13.sf).col(AppTheme.forestGreen),
                  ),
                  if (isMyZone)
                    'Ma zone'
                        .styledText(TS.w500.size(9.sf).col(AppTheme.slate))
                        .withPadding(horizontal: 6.sx, vertical: 2.sy)
                        .container(
                          color: AppTheme.surfaceTint,
                          borderRadius: 4.autoCircular,
                          border: Border.all(color: AppTheme.line),
                        ),
                ].row(spacing: 6.sx, crossAxisAlignment: .center),
                2.autoGap,
                stat.info.commune.styledText(
                  TS.w400.size(11.sf).col(AppTheme.ash),
                ),
              ].column(crossAxisAlignment: .start).expanded(),
            ].row(spacing: 10.sx, crossAxisAlignment: .center).expanded(),
            StatusBadge.zone(hasCuts: stat.hasCuts),
          ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .start),
          10.autoGap,
          if (stat.allCuts.isEmpty)
            'Aucune coupure signalée'
                .styledText(TS.w400.size(11.sf).col(AppTheme.ash))
                .withPadding(top: 8.sy)
                .container(
                  border: Border(
                    top: BorderSide(
                      color: AppTheme.line.withValues(alpha: 0.6),
                    ),
                  ),
                )
          else
            stat.allCuts
                .map(
                  (cut) => _ZoneCutRow(
                    cut: cut,
                    onTap: () => onCutTap(cut),
                  ),
                )
                .toList()
                .column(spacing: 6.sy, crossAxisAlignment: .stretch),
        ]
        .column(crossAxisAlignment: .stretch)
        .withPadding(all: 14.sr)
        .container(
          color: white,
          borderRadius: 16.autoCircular,
          border: Border.all(color: AppTheme.line),
        );
  }
}

class _ZoneCutRow extends StatelessWidget {
  final OutageReport cut;
  final VoidCallback onTap;

  const _ZoneCutRow({required this.cut, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return [
          [
            [
              cut.typeLabel.styledText(
                TS.w600.size(11.sf).col(AppTheme.forestGreen),
              ),
              '•'.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
              StatusBadge.fromStatus(cut.status),
              '• ${cut.timeAgo}'.styledText(
                TS.w400.size(11.sf).col(AppTheme.ash),
              ),
            ].row(spacing: 5.sx, crossAxisAlignment: .center),
            if (cut.note.isNotEmpty) ...[
              4.autoGap,
              cut.note.styledText(
                TS.w400.size(11.sf).col(AppTheme.slate),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ].column(crossAxisAlignment: .start).expanded(),
          '${cut.confirmations} conf.'.styledText(
            TS.w600.size(11.sf).col(AppTheme.forestGreen),
          ),
        ]
        .row(
          mainAxisAlignment: .spaceBetween,
          crossAxisAlignment: .start,
          spacing: 8.sx,
        )
        .withPadding(all: 10.sr)
        .container(
          color: AppTheme.surfaceTint,
          borderRadius: 12.autoCircular,
          border: Border.all(color: AppTheme.line.withValues(alpha: 0.8)),
        )
        .onTap(onTap);
  }
}
