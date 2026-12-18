import 'dart:async';

import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class OutageMap extends StatefulWidget {
  final double initialZoom;
  final bool interactive;

  const OutageMap({
    super.key,
    this.initialZoom = 12.8,
    this.interactive = true,
  });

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
      if (target != null && mounted && widget.interactive) {
        _mapController.move(target, 13.6);
      }
    });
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
      final userPos = store.activeUserLocation;

      return FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: userPos,
          initialZoom: widget.initialZoom,
          minZoom: 10,
          maxZoom: 18,
          interactionOptions: InteractionOptions(
            flags: widget.interactive
                ? InteractiveFlag.all
                : InteractiveFlag.none,
          ),
          onTap: (_, _) {
            if (widget.interactive) controller.clearMarker();
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'bj.coupure.app',
            evictErrorTileStrategy: EvictErrorTileStrategy.notVisible,
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: userPos,
                width: 48.sr,
                height: 48.sr,
                child: const _UserPulseMarker(),
              ),
              ...reports.map((report) {
                final isSelected = selectedId == report.id;
                return Marker(
                  point: report.location,
                  width: 56.sr,
                  height: 58.sr,
                  child: _OutagePinMarker(
                    report: report,
                    selected: isSelected,
                    onTap: widget.interactive
                        ? () => controller.selectMarker(report.id)
                        : null,
                  ),
                );
              }),
            ],
          ),
        ],
      );
    });
  }
}

class _UserPulseMarker extends StatelessWidget {
  const _UserPulseMarker();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        shrink
            .container(
              width: 34.sr,
              height: 34.sr,
              color: const Color(0xFF2563EB).withValues(alpha: 0.24),
              shape: BoxShape.circle,
            )
            .animate(onPlay: (c) => c.repeat())
            .scale(
              begin: const Offset(0.65, 0.65),
              end: const Offset(1.45, 1.45),
              duration: 1800.ms,
              curve: Curves.easeOut,
            )
            .fade(begin: 0.85, end: 0, duration: 1800.ms),
        shrink.container(
          width: 15.sr,
          height: 15.sr,
          color: const Color(0xFF2563EB),
          shape: BoxShape.circle,
          border: Border.all(color: white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: black.withValues(alpha: 0.22),
              blurRadius: 6,
            ),
          ],
        ),
      ],
    );
  }
}

class _OutagePinMarker extends StatelessWidget {
  final OutageReport report;
  final bool selected;
  final VoidCallback? onTap;

  const _OutagePinMarker({
    required this.report,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pinColor = report.isResolved
        ? AppTheme.emeraldDot
        : (report.type == OutageType.eau
            ? AppTheme.waterBlue
            : AppTheme.electricAmber);

    return [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Svg(report.svgIcon, size: 17.sf, color: white)
                  .center()
                  .fastBox(
                    width: 40.sr,
                    height: 40.sr,
                    color: selected ? AppTheme.inkBlack : pinColor,
                    borderRadius: 100.autoCircular,
                    border: Border.all(color: white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: pinColor.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
              '${report.confirmations}'
                  .styledText(TS.w700.size(9.sf).col(white))
                  .withPadding(horizontal: 5.sx, vertical: 1.5.sy)
                  .container(
                    color: selected ? AppTheme.alertRed : AppTheme.inkBlack,
                    borderRadius: 100.autoCircular,
                    border: Border.all(color: white, width: 1.4),
                  )
                  .positioned(top: -3, right: -4),
            ],
          ),
          shrink.container(
            width: 7.sr,
            height: 7.sr,
            color: selected ? AppTheme.inkBlack : pinColor,
            shape: BoxShape.circle,
            border: Border.all(color: white, width: 1.5),
          ),
        ]
        .column(mainAxisSize: .min, crossAxisAlignment: .center, spacing: 2.sy)
        .scaled(selected ? 1.15 : 1.0, 200.ms)
        .onTap(onTap);
  }
}
