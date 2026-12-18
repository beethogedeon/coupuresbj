import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/views/report_detail_view.dart';
import 'package:coupurebj/widgets/auto_image_carousel.dart';
import 'package:coupurebj/widgets/report_bottom_sheet.dart';
import 'package:coupurebj/widgets/status_badge.dart';

class LiveReportView extends StatefulWidget {
  const LiveReportView({super.key});

  @override
  State<LiveReportView> createState() => _LiveReportViewState();
}

class _LiveReportViewState extends State<LiveReportView> {
  final _query = ''.rx;
  final _statusFilter = 'all'.rx;

  static const _images = [
    'assets/images/hero_grid.jpg',
    'assets/images/hero_soneb_tower.jpg',
    'assets/images/hero_sbee_night.jpg',
    'assets/images/hero_soneb_tap.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final safeTop = context.padding.top;
    final carouselHeight = 200.sy + safeTop;

    return Rxb(() {
      final q = _query.value.trim();
      final status = _statusFilter.value;
      var results = store.reports.value.where((r) {
        if (status == 'ongoing') return r.isOngoing;
        if (status == 'resolved') return r.isResolved;
        return true;
      }).toList();

      if (q.isNotEmpty) {
        results = results.searchText(
          q,
          (r) => '${r.zone} ${r.note} ${r.typeLabel}',
        );
      }

      return [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AutoImageCarousel(
              imagePaths: _images,
              height: carouselHeight,
            ),
            shrink
                .container(
                  height: safeTop + 64.sy,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      black.withValues(alpha: 0.48),
                      black.withValues(alpha: 0.0),
                    ],
                  ),
                )
                .positioned(top: 0, left: 0, right: 0),
            shrink
                .container(
                  height: 92.sy,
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
              'Direct'.styledText(TS.w700.size(22.sf).col(white)),
              '${store.ongoingCount} en cours'
                  .styledText(TS.w600.size(12.sf).col(white))
                  .withPadding(horizontal: 11.sx, vertical: 5.sy)
                  .container(
                    color: black.withValues(alpha: 0.45),
                    borderRadius: 100.autoCircular,
                  ),
            ]
                .row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center)
                .positioned(top: safeTop + 12.sy, left: 16.sx, right: 16.sx),
            [
              TextField(
                    onChanged: _query.set,
                    style: TS.w400.size(13.sf).col(AppTheme.inkBlack),
                    decoration: InputDecoration(
                      hintText: 'Rechercher un quartier...',
                      hintStyle: TS.w400.size(13.sf).col(AppTheme.ash),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18.sf,
                        color: AppTheme.ash,
                      ),
                      filled: true,
                      fillColor: white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.sx,
                        vertical: 12.sy,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: 100.autoCircular,
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: 100.autoCircular,
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: 100.autoCircular,
                        borderSide: const BorderSide(
                          color: AppTheme.inkBlack,
                          width: 1.2,
                        ),
                      ),
                    ),
                  )
                  .container(
                    borderRadius: 100.autoCircular,
                    boxShadow: [
                      BoxShadow(
                        color: black.withValues(alpha: 0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
              10.autoGap,
              'Signaler une coupure'
                  .styledText(TS.w700.size(14.sf).col(white))
                  .center()
                  .withPadding(vertical: 14.sy)
                  .container(
                    color: AppTheme.alertRed,
                    borderRadius: 100.autoCircular,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.alertRed.withValues(alpha: 0.28),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  )
                  .onTap(() => ReportBottomSheet.show(context))
                  .fastPressable(),
            ]
                .column(crossAxisAlignment: .stretch)
                .positioned(left: 16.sx, right: 16.sx, bottom: -46.sy),
          ],
        ),
        62.autoGap,
        [
          [
            _StatusFilterChip(
              label: 'Tout',
              selected: status == 'all',
              onTap: () => _statusFilter.set('all'),
            ),
            _StatusFilterChip(
              label: 'En cours',
              selected: status == 'ongoing',
              onTap: () => _statusFilter.set('ongoing'),
            ),
            _StatusFilterChip(
              label: 'Résolus',
              selected: status == 'resolved',
              onTap: () => _statusFilter.set('resolved'),
            ),
          ].row(spacing: 8.sx),
          12.autoGap,
          if (results.isEmpty)
            'Aucun signalement.'
                .styledText(
                  TS.w400.size(12.sf).col(AppTheme.ash),
                  align: TextAlign.center,
                )
                .withPadding(vertical: 32.sy)
          else
            ...results.map(
              (item) => _CompactLiveRow(
                report: item,
                onTap: () => context.goTo(ReportDetailView(reportId: item.id)),
              ).withPadding(bottom: 8.sy),
            ),
        ].column(crossAxisAlignment: .stretch).withPadding(
          horizontal: 16.sx,
          bottom: 108.sy,
        ),
      ].column(crossAxisAlignment: .stretch).scrollable().container(color: white);
    });
  }
}

class _CompactLiveRow extends StatelessWidget {
  final OutageReport report;
  final VoidCallback onTap;

  const _CompactLiveRow({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return [
          [
            report.zone
                .styledText(
                  TS.w700.size(14.sf).col(AppTheme.inkBlack),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
                .expanded(),
            report.timeAgo.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
          ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center),
          4.autoGap,
          [
            '${report.typeLabel} • ${report.confirmations} conf.'.styledText(
              TS.w400.size(12.sf).col(AppTheme.slate),
            ),
            StatusBadge.fromStatus(report.status),
          ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center),
          if (report.note.isNotEmpty) ...[
            6.autoGap,
            report.note.styledText(
              TS.w400.size(12.sf).col(AppTheme.ash),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ]
        .column(crossAxisAlignment: .stretch)
        .withPadding(horizontal: 16.sx, vertical: 13.sy)
        .container(
          color: AppTheme.neutralSurface,
          borderRadius: 20.autoCircular,
        )
        .onTap(onTap);
  }
}

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusFilterChip({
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
