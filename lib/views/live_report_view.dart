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

  static const _slides = [
    CarouselSlide(
      assetPath: 'assets/images/hero_grid.jpg',
      tag: 'SBEE • ÉLECTRICITÉ',
      title: 'Réseau électrique en direct',
    ),
    CarouselSlide(
      assetPath: 'assets/images/hero_soneb_tower.jpg',
      tag: 'SONEB • EAU',
      title: 'Distribution et pression eau',
    ),
    CarouselSlide(
      assetPath: 'assets/images/hero_sbee_night.jpg',
      tag: 'SBEE • GRAND COTONOU',
      title: 'Suivi des délestages nocturnes',
    ),
    CarouselSlide(
      assetPath: 'assets/images/hero_soneb_tap.jpg',
      tag: 'SONEB • QUARTIERS',
      title: 'Signalements rétablissement eau',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final safeTop = context.padding.top;

    return Rxb(() {
      final q = _query.value.trim();
      final status = _statusFilter.value;
      var results = store.reports.value.where((r) {
        if (status == 'ongoing') return r.isOngoing;
        if (status == 'resolved') return r.isResolved;
        return true;
      }).toList();

      if (q.isNotEmpty) {
        results = results.searchText(q, (r) => '${r.zone} ${r.note} ${r.typeLabel}');
      }

      return [
        [
          'Direct'.styledText(TS.w700.size(22.sf).col(AppTheme.inkBlack)),
          '${store.ongoingCount} en cours'.styledText(
            TS.w600.size(12.sf).col(AppTheme.alertRed),
          ),
        ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center),
        12.autoGap,
        const AutoImageCarousel(slides: _slides),
        12.autoGap,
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
            fillColor: AppTheme.neutralSurface,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.sx,
              vertical: 11.sy,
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
              borderSide: const BorderSide(color: AppTheme.inkBlack, width: 1.2),
            ),
          ),
        ),
        12.autoGap,
        'Signaler une coupure'
            .styledText(TS.w700.size(14.sf).col(white))
            .center()
            .withPadding(vertical: 14.sy)
            .container(
              color: AppTheme.alertRed,
              borderRadius: 100.autoCircular,
            )
            .onTap(() => ReportBottomSheet.show(context))
            .fastPressable(),
        16.autoGap,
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
