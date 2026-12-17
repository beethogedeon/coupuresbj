import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/views/report_detail_view.dart';
import 'package:coupurebj/widgets/outage_card.dart';
import 'package:coupurebj/widgets/outage_map.dart';

class MapFeedView extends StatelessWidget {
  const MapFeedView({super.key});

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;

    return [
      const OutageMap().sized(height: 255.sy),
      Rxb(() {
        final reports = store.sortedFilteredReports;
        final ongoing = store.ongoingCount;
        final resolved = store.resolvedCount;
        final sort = store.currentSort.value;

        return [
          [
                _StatCard(
                  label: 'Coupures actuelles',
                  value: ongoing,
                  suffix: 'en cours',
                  valueColor: AppTheme.alertRed,
                ).expanded(),
                _StatCard(
                  label: "Résolus aujourd'hui",
                  value: resolved,
                  suffix: 'cas',
                  valueColor: AppTheme.emerald,
                ).expanded(),
              ]
              .row(spacing: 10.sx)
              .withPadding(horizontal: 16.sx, top: 12.sy, bottom: 4.sy),
          [
                [
                  'DANS VOTRE ZONE'.styledText(
                    TS.w600.size(12.sf).col(AppTheme.slate).spaceLetter(0.7),
                  ),
                  '${reports.length}'
                      .styledText(
                        TS.w600.size(11.sf).col(AppTheme.forestGreen),
                      )
                      .withPadding(horizontal: 8.sx, vertical: 2.sy)
                      .container(
                        color: AppTheme.surfaceTint,
                        borderRadius: 6.autoCircular,
                        border: Border.all(color: AppTheme.line),
                      ),
                ].row(spacing: 8.sx, crossAxisAlignment: .center),
                [
                      Svg('sort', size: 12.sf, color: AppTheme.ash),
                      (sort == OutageSort.status
                              ? "En cours d'abord"
                              : 'Trié par récence')
                          .styledText(TS.w500.size(11.sf).col(AppTheme.slate)),
                    ]
                    .row(spacing: 5.sx, crossAxisAlignment: .center)
                    .withPadding(horizontal: 10.sx, vertical: 5.sy)
                    .container(
                      color: AppTheme.surfaceTint,
                      borderRadius: 8.autoCircular,
                      border: Border.all(color: AppTheme.line),
                    )
                    .onTap(controller.toggleSort)
                    .fastPressable(),
              ]
              .row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center)
              .withPadding(horizontal: 16.sx, top: 8.sy, bottom: 10.sy)
              .container(
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.line.withValues(alpha: 0.6),
                  ),
                ),
              ),
          (reports.isEmpty
                  ? [
                      'Aucune coupure signalée pour ce filtre'.styledText(
                        TS.w500.size(13.sf).col(AppTheme.forestGreen),
                        align: TextAlign.center,
                      ),
                      4.autoGap,
                      'Tout semble calme dans votre zone pour le moment.'
                          .styledText(
                            TS.w400.size(12.sf).col(AppTheme.ash),
                            align: TextAlign.center,
                          ),
                    ]
                      .column(mainAxisSize: .min)
                      .withPadding(vertical: 36.sy, horizontal: 20.sx)
                      .center()
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        16.sx,
                        12.sy,
                        16.sx,
                        24.sy,
                      ),
                      itemCount: reports.length,
                      separatorBuilder: (_, _) => 10.autoGap,
                      itemBuilder: (context, index) {
                        final item = reports[index];
                        return OutageCard(
                          report: item,
                          onTap: () =>
                              context.goTo(ReportDetailView(reportId: item.id)),
                          onConfirmTap: () => controller.toggleConfirm(item.id),
                        ).fastSlideIn(
                          direction: FastSlideDirection.fromBottom,
                          distance: 0.08,
                          delay: (index * 40).ms,
                          duration: 240.ms,
                        );
                      },
                    ))
              .expanded(),
        ].column(crossAxisAlignment: .stretch).container(color: white);
      }).expanded(),
    ].column(crossAxisAlignment: .stretch);
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final String suffix;
  final Color valueColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.suffix,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return [
          label.styledText(TS.w400.size(11.sf).col(AppTheme.slate)),
          2.autoGap,
          [
            FastCounter(
              value: value,
              style: TS.w700.size(18.sf).col(valueColor),
            ),
            suffix.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
          ].row(
            spacing: 6.sx,
            crossAxisAlignment: .end,
          ),
        ]
        .column(crossAxisAlignment: .start)
        .withPadding(horizontal: 14.sx, vertical: 10.sy)
        .container(
          color: AppTheme.surfaceTint,
          borderRadius: 16.autoCircular,
          border: Border.all(color: AppTheme.line),
        );
  }
}
