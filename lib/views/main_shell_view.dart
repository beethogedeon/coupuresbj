import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/views/alerts_view.dart';
import 'package:coupurebj/views/live_report_view.dart';
import 'package:coupurebj/views/map_feed_view.dart';
import 'package:coupurebj/views/zones_view.dart';
import 'package:coupurebj/widgets/app_toast.dart';

class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  final _currentIndex = 0.rx;

  @override
  Widget build(BuildContext context) {
    return Rxb(() {
      final tabIndex = _currentIndex.value;
      final safeBottom = context.padding.bottom;

      return Scaffold(
        backgroundColor: white,
        body: Stack(
          children: [
            IndexedStack(
              index: tabIndex,
              children: const [
                MapFeedView(),
                LiveReportView(),
                ZonesView(),
                AlertsView(),
              ],
            ),
            const AppToast().positionedFill(),
            _FloatingBottomDock(
              currentIndex: tabIndex,
              onSelect: _currentIndex.set,
            ).positioned(
              left: 20.sx,
              right: 20.sx,
              bottom: safeBottom + 12.sy,
            ),
          ],
        ),
      );
    });
  }
}

class _FloatingBottomDock extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const _FloatingBottomDock({
    required this.currentIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const tabs = [
      ('map_tab', 'Carte'),
      ('broadcast', 'Direct'),
      ('zone_tab', 'Zones'),
      ('bell', 'Alertes'),
    ];

    return tabs
        .mapIndexed((i, tab) {
          final (icon, label) = tab;
          final isActive = currentIndex == i;
          final fg = isActive
              ? AppTheme.inkBlack
              : white.withValues(alpha: 0.72);

          return [
                Svg(icon, size: 18.sf, color: fg),
                if (isActive) ...[
                  6.sx.w,
                  label.styledText(
                    TS.w700.size(12.sf).col(AppTheme.inkBlack),
                  ),
                ],
              ]
              .row(mainAxisSize: .min, mainAxisAlignment: .center)
              .withPadding(
                horizontal: isActive ? 16.sx : 14.sx,
                vertical: 12.sy,
              )
              .fastBox(
                color: isActive ? white : transparent,
                borderRadius: 100.autoCircular,
              )
              .onTap(() => onSelect(i))
              .fastPressable();
        })
        .row(
          mainAxisAlignment: .spaceBetween,
          crossAxisAlignment: .center,
        )
        .withPadding(all: 5.sr)
        .container(
          color: AppTheme.inkBlack,
          borderRadius: 100.autoCircular,
          boxShadow: [
            BoxShadow(
              color: black.withValues(alpha: 0.2),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        );
  }
}
