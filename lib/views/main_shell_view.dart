import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/views/alerts_view.dart';
import 'package:coupurebj/views/map_feed_view.dart';
import 'package:coupurebj/views/zones_view.dart';
import 'package:coupurebj/widgets/app_toast.dart';
import 'package:coupurebj/widgets/report_bottom_sheet.dart';
import 'package:coupurebj/widgets/zone_selector_sheet.dart';

class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  final _currentIndex = 0.rx;

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;

    return Rxb(() {
      final tabIndex = _currentIndex.value;
      final currentZone = store.currentZone.value;
      final currentFilter = store.currentFilter.value;
      final totalCount = store.reports.value.length;

      return Scaffold(
        backgroundColor: white,
        body: Stack(
          children: [
            [
              _AppHeader(
                currentZone: currentZone,
                currentFilter: currentFilter,
                totalCount: totalCount,
                onZoneTap: () => ZoneSelectorSheet.show(context),
                onFilterChanged: controller.setFilter,
              ),
              IndexedStack(
                index: tabIndex,
                children: const [
                  MapFeedView(),
                  ZonesView(),
                  AlertsView(),
                ],
              ).expanded(),
            ].column(crossAxisAlignment: .stretch),
            const AppToast().positioned(
              top: context.padding.top + 12.sy,
              left: 16.sx,
              right: 16.sx,
            ),
          ],
        ),
        bottomNavigationBar: [
          FastVisibility(
            visible: tabIndex < 2,
            child: [
                  Svg('plus', color: AppTheme.inkBlack, size: 18.sr),
                  'Signaler une coupure ici'.styledText(
                    TS.w600.size(14.sf).col(AppTheme.inkBlack),
                  ),
                ]
                .row(mainAxisAlignment: .center, spacing: 8.sx)
                .withPadding(vertical: 14.sy, horizontal: 20.sx)
                .container(
                  color: AppTheme.mintGreen,
                  borderRadius: 16.autoCircular,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.forestGreen.withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                )
                .onTap(() => ReportBottomSheet.show(context))
                .fastPressable()
                .withPadding(horizontal: 14.sx, top: 8.sy),
          ),
          _BottomNavPill(
            currentIndex: tabIndex,
            onSelect: _currentIndex.set,
          ).withPadding(
            horizontal: 10.sx,
            top: 8.sy,
            bottom: context.padding.bottom + 10.sy,
          ),
        ]
            .column(mainAxisSize: .min, crossAxisAlignment: .stretch)
            .container(
              color: white,
              border: const Border(top: BorderSide(color: AppTheme.line)),
            ),
      );
    });
  }
}

class _AppHeader extends StatelessWidget {
  final String currentZone;
  final OutageFilter currentFilter;
  final int totalCount;
  final VoidCallback onZoneTap;
  final ValueChanged<OutageFilter> onFilterChanged;

  const _AppHeader({
    required this.currentZone,
    required this.currentFilter,
    required this.totalCount,
    required this.onZoneTap,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return [
          Image.asset(
            'assets/images/logo_light.png',
            height: 32.sy,
          ).align(Alignment.centerLeft),
          4.autoGap,
          [
                Svg('location_pin', size: 15.sf, color: AppTheme.slate),
                'Ma zone : '.styledText(TS.w400.size(12.sf).col(AppTheme.slate)),
                currentZone.styledText(
                  TS.w600
                      .size(12.sf)
                      .col(AppTheme.forestGreen)
                      .decorate(
                        TextDecoration.underline,
                        color: AppTheme.line,
                      ),
                ),
                Svg('chevron_down', size: 13.sf, color: AppTheme.ash),
              ]
              .row(mainAxisSize: .min, crossAxisAlignment: .center, spacing: 3.sx)
              .withPadding(vertical: 2.sy)
              .onTap(onZoneTap)
              .align(Alignment.centerLeft),
          12.autoGap,
          [
            _FilterChip(
              label: 'Tout ($totalCount)',
              selected: currentFilter == OutageFilter.all,
              onTap: () => onFilterChanged(OutageFilter.all),
            ),
            _FilterChip(
              label: 'Électricité',
              icon: 'bolt',
              selected: currentFilter == OutageFilter.electricite,
              onTap: () => onFilterChanged(OutageFilter.electricite),
            ),
            _FilterChip(
              label: 'Eau',
              icon: 'droplet',
              selected: currentFilter == OutageFilter.eau,
              onTap: () => onFilterChanged(OutageFilter.eau),
            ),
          ].row(spacing: 6.sx).scrollable(scrollDirection: Axis.horizontal),
        ]
        .column(crossAxisAlignment: .stretch)
        .withPadding(
          top: context.padding.top + 8.sy,
          left: 16.sx,
          right: 16.sx,
          bottom: 12.sy,
        )
        .container(
          color: white,
          border: const Border(bottom: BorderSide(color: AppTheme.line)),
        );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String? icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? white : AppTheme.slate;

    return [
          if (icon != null) Svg(icon!, size: 14.sf, color: fg),
          label.styledText((selected ? TS.w600 : TS.w500).size(12.sf).col(fg)),
        ]
        .row(mainAxisSize: .min, spacing: 5.sx, crossAxisAlignment: .center)
        .withPadding(horizontal: 12.sx, vertical: 7.sy)
        .fastBox(
          color: selected ? AppTheme.forestGreen : AppTheme.surfaceTint,
          borderRadius: 10.autoCircular,
          border: Border.all(
            color: selected ? AppTheme.forestGreen : AppTheme.line,
          ),
        )
        .onTap(onTap)
        .fastPressable();
  }
}

class _BottomNavPill extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const _BottomNavPill({required this.currentIndex, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const tabs = [
      ('map_tab', 'Carte'),
      ('zone_tab', 'Zone'),
      ('bell', 'Mes alertes'),
    ];

    return Row(
          mainAxisSize: .min,
          mainAxisAlignment: .spaceEvenly,
          children: tabs.mapIndexed((i, tab) {
            final (icon, label) = tab;
            final isActive = currentIndex == i;
            final color = isActive ? white : AppTheme.inkBlack;
            final bgcolor = isActive ? AppTheme.forestGreen : transparent;

            return Row(
                  spacing: 5.sx,
                  mainAxisAlignment: .center,
                  children: [
                    Svg(icon, size: 18.sf, color: color),
                    label.styledText(
                      (isActive ? TS.w600 : TS.w500).size(11.sf).col(color),
                    ),
                  ],
                )
                .withPadding(vertical: 10.sy)
                .fastBox(color: bgcolor)
                .onTap(() => onSelect(i))
                .container(
                  border: i != 1
                      ? null
                      : Border.symmetric(
                          vertical: BorderSide(
                            color: AppTheme.forestGreen.withAlpha(30),
                            width: 1,
                          ),
                        ),
                )
                .expanded();
          }),
        )
        .clipped(1000.radius)
        .container(
          color: AppTheme.surfaceTint,
          borderRadius: 1000.radius,
          border: Border.all(
            color: AppTheme.forestGreen.withAlpha(30),
            width: 1,
          ),
        );
  }
}
