import 'dart:async';

import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/views/report_detail_view.dart';
import 'package:coupurebj/widgets/status_badge.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class OutageMap extends StatefulWidget {
  const OutageMap({super.key});

  @override
  State<OutageMap> createState() => _OutageMapState();
}

class _OutageMapState extends State<OutageMap> {
  final _mapController = MapController();
  late final StreamSubscription<LatLng?> _focusSub;

  @override
  void initState() {
    super.initState();
    final store = OutageStore.instance;
    _focusSub = store.mapFocusTarget.stream.listen((target) {
      if (target != null && mounted) {
        _mapController.move(target, 13.5);
      }
    });
    OutageController.instance.locateUser(updateZone: false, silent: true);
  }

  @override
  void dispose() {
    _focusSub.cancel();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;

    return Rxb(() {
      final reports = store.filteredReports;
      final selectedId = store.selectedMarkerId.value;
      final selectedReport = store.selectedReport;
      final userPos = store.activeUserLocation;
      final locating = store.isLocating.value;

      return Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: userPos,
              initialZoom: 12.6,
              minZoom: 10,
              maxZoom: 18,
              onTap: (_, _) => controller.clearMarker(),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'bj.coupure.app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: userPos,
                    width: 64.sr,
                    height: 54.sr,
                    child: const _UserLocationMarker(),
                  ),
                  ...reports.map((report) {
                    final isSelected = selectedId == report.id;
                    return Marker(
                      point: report.location,
                      width: 48.sr,
                      height: 48.sr,
                      child: _OutagePinMarker(
                        report: report,
                        selected: isSelected,
                        onTap: () => controller.selectMarker(report.id),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          _RecenterButton(
            isLoading: locating,
            onTap: controller.recenterMap,
          ).positioned(top: 12.sy, right: 12.sx),
          if (selectedReport != null)
            _MarkerPreviewCard(
              report: selectedReport,
              onTap: () => context.goTo(ReportDetailView(reportId: selectedReport.id)),
              onClose: controller.clearMarker,
            )
                .fastSlideIn(
                  direction: FastSlideDirection.fromBottom,
                  distance: 0.2,
                  duration: 220.ms,
                )
                .positioned(left: 12.sx, right: 12.sx, bottom: 12.sy),
        ],
      ).container(
        border: const Border(bottom: BorderSide(color: AppTheme.line)),
      );
    });
  }
}

class _UserLocationMarker extends StatelessWidget {
  const _UserLocationMarker();

  @override
  Widget build(BuildContext context) {
    return [
      Stack(
        alignment: Alignment.center,
        children: [
          shrink
              .container(
                width: 28.sr,
                height: 28.sr,
                color: AppTheme.forestGreen.withValues(alpha: 0.22),
                shape: BoxShape.circle,
              )
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(0.7, 0.7),
                end: const Offset(1.5, 1.5),
                duration: 1800.ms,
                curve: Curves.easeOut,
              )
              .fade(begin: 0.8, end: 0, duration: 1800.ms),
          shrink.container(
            width: 14.sr,
            height: 14.sr,
            color: AppTheme.forestGreen,
            shape: BoxShape.circle,
            border: Border.all(color: white, width: 2),
          ),
        ],
      ),
      2.autoGap,
      'Vous'
          .styledText(TS.w600.size(9.sf).col(AppTheme.forestGreen))
          .withPadding(horizontal: 6.sx, vertical: 2.sy)
          .container(
            color: white.withValues(alpha: 0.92),
            borderRadius: 6.autoCircular,
            border: Border.all(color: AppTheme.line),
          ),
    ].column(mainAxisSize: .min, crossAxisAlignment: .center);
  }
}

class _OutagePinMarker extends StatelessWidget {
  final OutageReport report;
  final bool selected;
  final VoidCallback onTap;

  const _OutagePinMarker({
    required this.report,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Svg(
                  report.svgIcon,
                  size: 16.sf,
                  color: selected ? white : AppTheme.forestGreen,
                )
                .center()
                .fastBox(
                  width: 34.sr,
                  height: 34.sr,
                  color: selected ? AppTheme.forestGreen : white,
                  borderRadius: 100.autoCircular,
                  border: Border.all(
                    color: selected
                        ? AppTheme.forestGreen
                        : const Color(0xFFD1D5DB),
                    width: selected ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: black.withValues(alpha: 0.14),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
            '${report.confirmations}'
                .styledText(TS.w700.size(9.sf).col(white))
                .withPadding(horizontal: 4.sx, vertical: 1.sy)
                .container(
                  color: selected ? AppTheme.alertRed : AppTheme.forestGreen,
                  borderRadius: 100.autoCircular,
                  border: Border.all(color: white, width: 1.2),
                )
                .positioned(top: 2, right: 2),
          ],
        )
        .scaled(selected ? 1.15 : 1.0, 200.ms)
        .onTap(onTap);
  }
}

class _RecenterButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _RecenterButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return (isLoading
            ? const CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.forestGreen,
              ).sizedSquare(16.sr)
            : Svg('recenter', size: 17.sf, color: AppTheme.forestGreen))
        .withPadding(all: 9.sr)
        .container(
          color: white.withValues(alpha: 0.95),
          borderRadius: 12.autoCircular,
          border: Border.all(color: AppTheme.line),
          boxShadow: [
            BoxShadow(
              color: black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        )
        .onTap(onTap)
        .fastPressable();
  }
}

class _MarkerPreviewCard extends StatelessWidget {
  final OutageReport report;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _MarkerPreviewCard({
    required this.report,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return [
          Svg(report.svgIcon, size: 16.sf, color: white)
              .center()
              .container(
                width: 34.sr,
                height: 34.sr,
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
              '• ${report.timeAgo}'.styledText(
                TS.w400.size(11.sf).col(AppTheme.ash),
              ),
            ].row(spacing: 6.sx, crossAxisAlignment: .center),
            3.autoGap,
            [
              report.typeLabel.styledText(
                TS.w500.size(11.sf).col(AppTheme.slate),
              ),
              '•'.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
              StatusBadge.fromStatus(report.status),
            ].row(spacing: 6.sx, crossAxisAlignment: .center),
            3.autoGap,
            (report.note.isNotEmpty
                    ? report.note
                    : 'Signalé par un habitant du quartier.')
                .styledText(
                  TS.w400.size(11.sf).col(AppTheme.ash),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          ].column(crossAxisAlignment: .start).expanded(),
          Svg('close', size: 15.sf, color: AppTheme.ash)
              .withPadding(all: 4.sr)
              .onTap(onClose),
        ]
        .row(spacing: 10.sx, crossAxisAlignment: .start)
        .withPadding(all: 12.sr)
        .container(
          color: white.withValues(alpha: 0.96),
          borderRadius: 16.autoCircular,
          border: Border.all(color: AppTheme.line),
          boxShadow: [
            BoxShadow(
              color: black.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        )
        .onTap(onTap);
  }
}
