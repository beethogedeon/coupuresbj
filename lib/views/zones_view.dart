import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/models/zone_status.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/views/report_detail_view.dart';
import 'package:coupurebj/widgets/status_badge.dart';
import 'package:coupurebj/widgets/zone_selector_sheet.dart';

class ZonesView extends StatelessWidget {
  const ZonesView({super.key});

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;
    final safeTop = context.padding.top;

    return Rxb(() {
      final allStats = store.allZoneStats;
      final zones = store.filteredZoneStats;
      final disturbedCount = store.disturbedZonesCount;
      final activeCount = store.activeCutsInZonesCount;
      final resolvedCount = store.resolvedCount;
      final currentFilter = store.currentZoneFilter.value;
      final currentZone = store.currentZone.value;

      return [
        Stack(
          children: [
            Image.asset(
              'assets/images/hero_grid.jpg',
              width: double.infinity,
              height: 175.sy + safeTop,
              fit: BoxFit.cover,
            ),
            shrink
                .container(
                  height: 90.sy,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      white.withValues(alpha: 0.0),
                      white,
                    ],
                  ),
                )
                .positioned(left: 0, right: 0, bottom: 0),
            [
                  currentZone
                      .styledText(
                        TS.w600.size(12.sf).col(AppTheme.inkBlack),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                      .flexible(),
                  Svg('chevron_down', size: 13.sf, color: AppTheme.ash),
                ]
                .row(mainAxisSize: .min, spacing: 5.sx, crossAxisAlignment: .center)
                .withPadding(horizontal: 14.sx, vertical: 9.sy)
                .container(
                  color: white.withValues(alpha: 0.94),
                  borderRadius: 100.autoCircular,
                  boxShadow: [
                    BoxShadow(
                      color: black.withValues(alpha: 0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                )
                .onTap(() => ZoneSelectorSheet.show(context))
                .fastPressable()
                .positioned(top: safeTop + 10.sy, left: 16.sx),
          ],
        ),
        [
          'État par zone'.styledText(
            TS.w700.size(22.sf).col(AppTheme.inkBlack),
          ),
          2.autoGap,
          'Cotonou & Abomey-Calavi'.styledText(
            TS.w400.size(12.sf).col(AppTheme.slate),
          ),
          16.autoGap,
          [
                _KpiColumn(value: disturbedCount, label: 'Perturbées').expanded(),
                _KpiColumn(value: activeCount, label: 'En cours').expanded(),
                _KpiColumn(value: resolvedCount, label: 'Résolues').expanded(),
              ]
              .row(crossAxisAlignment: .center)
              .withPadding(vertical: 14.sy)
              .container(
                color: white,
                border: const Border.symmetric(
                  horizontal: BorderSide(color: AppTheme.line),
                ),
              ),
          18.autoGap,
          'Quartiers suivis'.styledText(
            TS.w700.size(15.sf).col(AppTheme.inkBlack),
          ),
          10.autoGap,
          allStats
              .map(
                (stat) => _ZoneChipItem(
                  stat: stat,
                  isSelected: stat.info.name == currentZone,
                  onTap: () => controller.setZone(stat.info.name),
                ),
              )
              .toList()
              .row(spacing: 8.sx)
              .scrollable(scrollDirection: Axis.horizontal),
          18.autoGap,
          [
            _ZoneFilterPill(
              label: 'Toutes',
              selected: currentFilter == ZoneFilter.all,
              onTap: () => controller.setZoneFilter(ZoneFilter.all),
            ),
            _ZoneFilterPill(
              label: 'Perturbées',
              selected: currentFilter == ZoneFilter.disturbed,
              onTap: () => controller.setZoneFilter(ZoneFilter.disturbed),
            ),
            _ZoneFilterPill(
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
                .withPadding(all: 18.sr)
                .container(
                  color: AppTheme.neutralSurface,
                  borderRadius: 20.autoCircular,
                )
          else
            ...zones.map(
              (stat) => _ZoneDetailCard(
                stat: stat,
                isMyZone: stat.info.name == currentZone,
                onCutTap: (cut) =>
                    context.goTo(ReportDetailView(reportId: cut.id)),
              ).withPadding(bottom: 10.sy),
            ),
        ].column(crossAxisAlignment: .stretch).withPadding(
          horizontal: 16.sx,
          top: 4.sy,
          bottom: 108.sy,
        ),
      ].column(crossAxisAlignment: .stretch).scrollable().container(color: white);
    });
  }
}

class _KpiColumn extends StatelessWidget {
  final int value;
  final String label;

  const _KpiColumn({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return [
      FastCounter(
        value: value,
        style: TS.w700.size(22.sf).col(AppTheme.inkBlack),
      ),
      3.autoGap,
      label.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
    ].column(mainAxisSize: .min, crossAxisAlignment: .center);
  }
}

class _ZoneChipItem extends StatelessWidget {
  final ZoneStatus stat;
  final bool isSelected;
  final VoidCallback onTap;

  const _ZoneChipItem({
    required this.stat,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return [
          stat.info.quartier.styledText(
            (isSelected ? TS.w700 : TS.w600)
                .size(12.sf)
                .col(isSelected ? white : AppTheme.inkBlack),
          ),
          2.autoGap,
          stat.info.commune.styledText(
            TS.w400
                .size(10.sf)
                .col(isSelected ? white.withValues(alpha: 0.72) : AppTheme.ash),
          ),
        ]
        .column(mainAxisSize: .min, crossAxisAlignment: .start)
        .withPadding(horizontal: 14.sx, vertical: 10.sy)
        .fastBox(
          color: isSelected ? AppTheme.inkBlack : AppTheme.neutralSurface,
          borderRadius: 20.autoCircular,
        )
        .onTap(onTap)
        .fastPressable();
  }
}

class _ZoneFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ZoneFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return label
        .styledText(
          (selected ? TS.w600 : TS.w500)
              .size(12.sf)
              .col(selected ? white : AppTheme.inkBlack),
        )
        .withPadding(horizontal: 15.sx, vertical: 8.sy)
        .fastBox(
          color: selected ? AppTheme.inkBlack : AppTheme.neutralSurface,
          borderRadius: 100.autoCircular,
        )
        .onTap(onTap)
        .fastPressable();
  }
}

class _ZoneDetailCard extends StatelessWidget {
  final ZoneStatus stat;
  final bool isMyZone;
  final void Function(OutageReport) onCutTap;

  const _ZoneDetailCard({
    required this.stat,
    required this.isMyZone,
    required this.onCutTap,
  });

  @override
  Widget build(BuildContext context) {
    return [
          [
            [
              [
                stat.info.quartier.styledText(
                  TS.w700.size(14.sf).col(AppTheme.inkBlack),
                ),
                if (isMyZone)
                  '• Ma zone'.styledText(TS.w500.size(11.sf).col(AppTheme.ash)),
              ].row(spacing: 5.sx, crossAxisAlignment: .center),
              2.autoGap,
              stat.info.commune.styledText(
                TS.w400.size(11.sf).col(AppTheme.ash),
              ),
            ].column(crossAxisAlignment: .start).expanded(),
            StatusBadge.zone(hasCuts: stat.hasCuts),
          ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .start),
          10.autoGap,
          if (stat.allCuts.isEmpty)
            'Aucune coupure signalée'
                .styledText(TS.w400.size(11.sf).col(AppTheme.ash))
                .withPadding(top: 8.sy)
                .container(
                  border: const Border(top: BorderSide(color: AppTheme.line)),
                )
          else
            stat.allCuts
                .map(
                  (cut) => [
                        [
                          [
                            cut.typeLabel.styledText(
                              TS.w600.size(12.sf).col(AppTheme.inkBlack),
                            ),
                            '•'.styledText(
                              TS.w400.size(11.sf).col(AppTheme.ash),
                            ),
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
                          TS.w600.size(11.sf).col(AppTheme.inkBlack),
                        ),
                      ]
                      .row(
                        mainAxisAlignment: .spaceBetween,
                        crossAxisAlignment: .start,
                        spacing: 8.sx,
                      )
                      .withPadding(all: 12.sr)
                      .container(
                        color: AppTheme.neutralSurface,
                        borderRadius: 16.autoCircular,
                      )
                      .onTap(() => onCutTap(cut)),
                )
                .toList()
                .column(spacing: 6.sy, crossAxisAlignment: .stretch),
        ]
        .column(crossAxisAlignment: .stretch)
        .withPadding(all: 16.sr)
        .container(
          color: white,
          borderRadius: 24.autoCircular,
          border: Border.all(color: AppTheme.line),
        );
  }
}
