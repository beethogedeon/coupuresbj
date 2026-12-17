import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/services/outage_service.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/widgets/app_bottom_sheet.dart';

class ZoneSelectorSheet extends StatelessWidget {
  const ZoneSelectorSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context,
      title: 'Changer ma zone',
      child: const ZoneSelectorSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;

    return Rxb(() {
      final activeZone = store.currentZone.value;
      final locating = store.isLocating.value;

      return [
        [
              Svg(
                'recenter',
                size: 16.sf,
                color: AppTheme.forestGreen,
              ),
              (locating
                      ? 'Détection de votre position...'
                      : 'Utiliser ma position GPS')
                  .styledText(TS.w600.size(13.sf).col(AppTheme.forestGreen))
                  .expanded(),
              if (locating)
                const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.forestGreen,
                ).sizedSquare(14.sr),
            ]
            .row(spacing: 10.sx, crossAxisAlignment: .center)
            .withPadding(horizontal: 14.sx, vertical: 12.sy)
            .fastBox(
              color: AppTheme.surfaceTint,
              borderRadius: 12.autoCircular,
              border: Border.all(
                color: AppTheme.forestGreen.withValues(alpha: 0.35),
              ),
            )
            .onTap(() async {
              await controller.locateUser(updateZone: true);
              if (context.mounted) context.back();
            })
            .fastPressable(),
        10.autoGap,
        ...OutageService.zones.map((zone) {
          final isSelected = zone.name == activeZone;
          return [
                zone.name.styledText(
                  (isSelected ? TS.w600 : TS.w400)
                      .size(13.sf)
                      .col(AppTheme.forestGreen),
                ),
                if (isSelected)
                  'Actuel'.styledText(TS.w500.size(11.sf).col(AppTheme.slate)),
              ]
              .row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center)
              .withPadding(horizontal: 16.sx, vertical: 13.sy)
              .fastBox(
                color: isSelected ? AppTheme.surfaceTint : white,
                borderRadius: 12.autoCircular,
                border: Border.all(
                  color: isSelected ? AppTheme.forestGreen : AppTheme.line,
                  width: isSelected ? 1.4 : 1,
                ),
              )
              .onTap(() {
                controller.setZone(zone.name);
                context.back();
              })
              .fastPressable()
              .withPadding(bottom: 8.sy);
        }),
      ].column(mainAxisSize: .min, crossAxisAlignment: .stretch);
    });
  }
}
