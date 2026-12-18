import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/views/report_detail_view.dart';
import 'package:coupurebj/widgets/outage_card.dart';
import 'package:coupurebj/widgets/outage_map.dart';
import 'package:coupurebj/widgets/report_bottom_sheet.dart';
import 'package:coupurebj/widgets/status_badge.dart';
import 'package:coupurebj/widgets/zone_selector_sheet.dart';

class MapFeedView extends StatelessWidget {
  const MapFeedView({super.key});

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;
    final safeTop = context.padding.top;

    return Stack(
      children: [
        const OutageMap().positionedFill(),
        Rxb(() {
          final currentZone = store.currentZone.value;
          final currentFilter = store.currentFilter.value;
          final totalCount = store.reports.value.length;
          final locating = store.isLocating.value;

          return [
                [
                  [
                        Icon(
                          Icons.search_rounded,
                          size: 18.sf,
                          color: AppTheme.slate,
                        ),
                        currentZone
                            .styledText(
                              TS.w500.size(13.sf).col(AppTheme.inkBlack),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                            .expanded(),
                        Svg('chevron_down', size: 14.sf, color: AppTheme.ash),
                      ]
                      .row(spacing: 8.sx, crossAxisAlignment: .center)
                      .withPadding(horizontal: 16.sx, vertical: 13.sy)
                      .container(
                        color: white,
                        borderRadius: 100.autoCircular,
                        boxShadow: [
                          BoxShadow(
                            color: black.withValues(alpha: 0.1),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      )
                      .onTap(() => ZoneSelectorSheet.show(context))
                      .fastPressable()
                      .expanded(),
                  (locating
                          ? const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.inkBlack,
                            ).sizedSquare(16.sr)
                          : Icon(
                              Icons.near_me_rounded,
                              size: 19.sf,
                              color: AppTheme.inkBlack,
                            ))
                      .center()
                      .container(
                        width: 46.sr,
                        height: 46.sr,
                        color: white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: black.withValues(alpha: 0.1),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      )
                      .onTap(controller.recenterMap)
                      .fastPressable(),
                ].row(spacing: 8.sx, crossAxisAlignment: .center),
                10.autoGap,
                [
                  _FloatingFilterPill(
                    label: 'Tout ($totalCount)',
                    selected: currentFilter == OutageFilter.all,
                    onTap: () => controller.setFilter(OutageFilter.all),
                  ),
                  _FloatingFilterPill(
                    label: 'Électricité',
                    selected: currentFilter == OutageFilter.electricite,
                    onTap: () => controller.setFilter(OutageFilter.electricite),
                  ),
                  _FloatingFilterPill(
                    label: 'Eau',
                    selected: currentFilter == OutageFilter.eau,
                    onTap: () => controller.setFilter(OutageFilter.eau),
                  ),
                ].row(spacing: 7.sx).scrollable(scrollDirection: Axis.horizontal),
              ]
              .column(crossAxisAlignment: .stretch)
              .withPadding(top: safeTop + 10.sy, horizontal: 14.sx);
        }).positioned(top: 0, left: 0, right: 0),
        Rxb(() {
          final selected = store.selectedReport;
          if (selected == null) return shrink;

          return _FloatingMarkerPreview(
                report: selected,
                onTap: () =>
                    context.goTo(ReportDetailView(reportId: selected.id)),
                onClose: controller.clearMarker,
              )
              .fastSlideIn(
                direction: FastSlideDirection.fromBottom,
                distance: 0.16,
                duration: 220.ms,
              )
              .positioned(left: 14.sx, right: 14.sx, bottom: 265.sy);
        }),
        DraggableScrollableSheet(
          initialChildSize: 0.32,
          minChildSize: 0.24,
          maxChildSize: 0.82,
          snap: true,
          snapSizes: const [0.32, 0.58, 0.82],
          builder: (context, scrollController) {
            return Rxb(() {
              final reports = store.sortedFilteredReports;
              final ongoing = store.ongoingCount;
              final resolved = store.resolvedCount;
              final sort = store.currentSort.value;
              final zone = store.currentZoneInfo.quartier;

              return [
                    shrink
                        .container(
                          width: 40.sx,
                          height: 4.sy,
                          color: const Color(0xFFD6DAE0),
                          borderRadius: 100.autoCircular,
                        )
                        .center()
                        .withPadding(top: 10.sy, bottom: 8.sy),
                    '$zone • ${reports.length} ${reports.length > 1 ? 'signalements' : 'signalement'}'
                        .styledText(
                          TS.w600.size(13.sf).col(AppTheme.inkBlack),
                          align: TextAlign.center,
                        )
                        .withPadding(bottom: 10.sy),
                    Stack(
                      children: [
                        ListView(
                          controller: scrollController,
                          padding: EdgeInsets.fromLTRB(
                            16.sx,
                            68.sy,
                            16.sx,
                            108.sy,
                          ),
                          children: [
                            [
                              _QuickStatCard(
                                label: 'Coupures actuelles',
                                value: ongoing,
                                suffix: 'en cours',
                                valueColor: AppTheme.alertRed,
                              ).expanded(),
                              _QuickStatCard(
                                label: "Résolus aujourd'hui",
                                value: resolved,
                                suffix: 'cas',
                                valueColor: AppTheme.inkBlack,
                              ).expanded(),
                            ].row(spacing: 10.sx),
                            16.autoGap,
                            [
                              'DANS VOTRE ZONE'.styledText(
                                TS.w700
                                    .size(11.sf)
                                    .col(AppTheme.slate)
                                    .spaceLetter(0.7),
                              ),
                              (switch (sort) {
                                OutageSort.recency => 'Plus récents',
                                OutageSort.confirmations => 'Plus confirmés',
                                OutageSort.status => "En cours d'abord",
                              })
                                  .styledText(
                                    TS.w600.size(11.sf).col(AppTheme.inkBlack),
                                  )
                                  .withPadding(horizontal: 12.sx, vertical: 6.sy)
                                  .container(
                                    color: AppTheme.neutralSurface,
                                    borderRadius: 100.autoCircular,
                                  )
                                  .onTap(controller.toggleSort)
                                  .fastPressable(),
                            ].row(
                              mainAxisAlignment: .spaceBetween,
                              crossAxisAlignment: .center,
                            ),
                            10.autoGap,
                            if (reports.isEmpty)
                              'Aucune coupure pour ce filtre'
                                  .styledText(
                                    TS.w500.size(13.sf).col(AppTheme.ash),
                                    align: TextAlign.center,
                                  )
                                  .withPadding(vertical: 28.sy)
                            else
                              ...reports.map(
                                (item) => OutageCard(
                                  report: item,
                                  onTap: () => context.goTo(
                                    ReportDetailView(reportId: item.id),
                                  ),
                                  onConfirmTap: () =>
                                      controller.toggleConfirm(item.id),
                                ).withPadding(bottom: 10.sy),
                              ),
                          ],
                        ),
                        'Signaler une coupure'
                            .styledText(TS.w700.size(14.sf).col(white))
                            .center()
                            .withPadding(vertical: 15.sy)
                            .container(
                              color: AppTheme.alertRed,
                              borderRadius: 100.autoCircular,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.alertRed.withValues(alpha: 0.25),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            )
                            .onTap(() => ReportBottomSheet.show(context))
                            .fastPressable()
                            .withPadding(horizontal: 16.sx, bottom: 10.sy)
                            .container(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.0, 0.72, 1.0],
                                colors: [
                                  white,
                                  white.withValues(alpha: 0.94),
                                  white.withValues(alpha: 0.0),
                                ],
                              ),
                            )
                            .positioned(top: 0, left: 0, right: 0),
                      ],
                    ).expanded(),
                  ]
                  .column(crossAxisAlignment: .stretch)
                  .container(
                    color: white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32.sr),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: black.withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  );
            });
          },
        ),
      ],
    );
  }
}

class _FloatingFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FloatingFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? white : AppTheme.inkBlack;

    return label
        .styledText((selected ? TS.w600 : TS.w500).size(12.sf).col(fg))
        .withPadding(horizontal: 15.sx, vertical: 8.sy)
        .fastBox(
          color: selected ? AppTheme.inkBlack : white,
          borderRadius: 100.autoCircular,
          boxShadow: [
            BoxShadow(
              color: black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        )
        .onTap(onTap)
        .fastPressable();
  }
}

class _QuickStatCard extends StatelessWidget {
  final String label;
  final int value;
  final String suffix;
  final Color valueColor;

  const _QuickStatCard({
    required this.label,
    required this.value,
    required this.suffix,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return [
          label.styledText(TS.w500.size(11.sf).col(AppTheme.slate)),
          3.autoGap,
          [
            FastCounter(
              value: value,
              style: TS.w700.size(20.sf).col(valueColor),
            ),
            suffix.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
          ].row(spacing: 5.sx, crossAxisAlignment: .end),
        ]
        .column(crossAxisAlignment: .start)
        .withPadding(horizontal: 14.sx, vertical: 12.sy)
        .container(
          color: AppTheme.neutralSurface,
          borderRadius: 22.autoCircular,
        );
  }
}

class _FloatingMarkerPreview extends StatelessWidget {
  final OutageReport report;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _FloatingMarkerPreview({
    required this.report,
    required this.onTap,
    required this.onClose,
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
              '• ${report.timeAgo}'.styledText(
                TS.w400.size(11.sf).col(AppTheme.ash),
              ),
            ].row(spacing: 6.sx, crossAxisAlignment: .center),
            4.autoGap,
            [
              report.typeLabel.styledText(
                TS.w500.size(11.sf).col(AppTheme.slate),
              ),
              '•'.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
              StatusBadge.fromStatus(report.status),
            ].row(spacing: 6.sx, crossAxisAlignment: .center),
          ].column(crossAxisAlignment: .start).expanded(),
          Svg('close', size: 15.sf, color: AppTheme.ash)
              .withPadding(all: 7.sr)
              .container(
                color: AppTheme.neutralSurface,
                shape: BoxShape.circle,
              )
              .onTap(onClose),
        ]
        .row(spacing: 10.sx, crossAxisAlignment: .center)
        .withPadding(horizontal: 16.sx, vertical: 13.sy)
        .container(
          color: white,
          borderRadius: 24.autoCircular,
          boxShadow: [
            BoxShadow(
              color: black.withValues(alpha: 0.14),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        )
        .onTap(onTap);
  }
}
