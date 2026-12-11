import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/views/map_feed_view.dart';
import 'package:coupurebj/widgets/svg.dart';

import 'package:material_ui/material_ui.dart';

/// Coquille principale de l'application avec la barre de navigation inférieure.
class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  final _currentIndex = 0.rx;

  static const _tabTitles = <String>['Zone', 'Mes alertes'];

  @override
  Widget build(BuildContext context) {
    return Rxb(
      () => Scaffold(
        body: Column(
          crossAxisAlignment: .stretch,
          children: [
            Image.asset(
              'assets/images/logo_light.png',
              height: 40.sx,
            ).align(.topLeft).withPadding(top: 10),
            [
                  Svg('location_pin', size: 18.sf, color: AppTheme.slate),
                  'Ma zone :'.styledText(TS.w400.col(AppTheme.slate).size(13)),
                ]
                .row(crossAxisAlignment: .center, spacing: 4)
                .withPadding(horizontal: 10),
            20.autoGap,
            Rxb(
              () => IndexedStack(
                index: _currentIndex.value,
                children: [
                  MapFeedView(),
                  ..._tabTitles.map((title) => Center(child: Text(title))),
                ],
              ),
            ).expanded(),
          ],
        ),

        bottomNavigationBar: [
          _currentIndex.value < 2
              ? FloatingActionButton.extended(
                  onPressed: () {},
                  icon: Svg('plus', color: white, size: 20.sr),
                  label: const Text(
                    'Signaler une coupure ici',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ).withPadding(horizontal: 15).fastPop().fastPressable()
              : null,
          Row(
                mainAxisSize: .min,
                mainAxisAlignment: .spaceEvenly,
                children:
                    [
                      ('map_tab', 'Carte'),
                      ('zone_tab', 'Zone'),
                      ('bell', 'Mes alertes'),
                    ].mapIndexed((i, tab) {
                      final (icon, label) = tab;
                      final isActive = _currentIndex.value == i;
                      final color = isActive ? white : AppTheme.inkBlack;
                      final bgcolor = isActive
                          ? AppTheme.forestGreen
                          : transparent;
                      return Row(
                            spacing: 5,
                            mainAxisAlignment: .center,
                            children: [
                              Svg(icon, size: 20.sf, color: color),

                              label.styledText(TS.size(10.sf).col(color)),
                            ],
                          )
                          .withPadding(vertical: 10)
                          .fastBox(color: bgcolor)
                          .onTap(() {
                            _currentIndex.set(i);
                          })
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
                color: Color(0xFFF3F8F4),
                borderRadius: 1000.radius,
                border: Border.all(
                  color: AppTheme.forestGreen.withAlpha(30),
                  width: 1,
                ),
              )
              .withPadding(horizontal: 10, bottom: 10),
        ].column(mainAxisSize: .min, spacing: 10, crossAxisAlignment: .stretch),
      ),
    );
  }
}
