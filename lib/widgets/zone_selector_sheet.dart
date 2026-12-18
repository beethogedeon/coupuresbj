import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/services/outage_service.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/widgets/app_bottom_sheet.dart';

class ZoneSelectorSheet extends StatefulWidget {
  const ZoneSelectorSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context,
      title: 'Changer ma zone',
      child: const ZoneSelectorSheet(),
    );
  }

  @override
  State<ZoneSelectorSheet> createState() => _ZoneSelectorSheetState();
}

class _ZoneSelectorSheetState extends State<ZoneSelectorSheet> {
  final _query = ''.rx;

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;

    return [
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
            horizontal: 14.sx,
            vertical: 10.sy,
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
      10.autoGap,
      Rxb(() {
        final activeZone = store.currentZone.value;
        final locating = store.isLocating.value;
        final q = _query.value.trim();
        final zones = q.isEmpty
            ? OutageService.zones
            : OutageService.zones.searchText(q, (z) => z.name);

        return [
          [
                Svg('recenter', size: 15.sf, color: white),
                (locating
                        ? 'Détection en cours...'
                        : 'Utiliser ma position GPS')
                    .styledText(TS.w600.size(12.sf).col(white)),
                if (locating)
                  CircularProgressIndicator(
                    strokeWidth: 2,
                    color: white,
                  ).sizedSquare(13.sr),
              ]
              .row(mainAxisAlignment: .center, spacing: 8.sx)
              .withPadding(horizontal: 14.sx, vertical: 11.sy)
              .fastBox(
                color: AppTheme.inkBlack,
                borderRadius: 100.autoCircular,
              )
              .onTap(() async {
                await controller.locateUser(updateZone: true);
                if (context.mounted) context.back();
              })
              .fastPressable(),
          10.autoGap,
          if (zones.isEmpty)
            'Aucune zone trouvée'
                .styledText(
                  TS.w400.size(12.sf).col(AppTheme.ash),
                  align: TextAlign.center,
                )
                .withPadding(vertical: 16.sy)
          else
            ...zones.map((zone) {
              final isSelected = zone.name == activeZone;
              return [
                    [
                      zone.quartier.styledText(
                        (isSelected ? TS.w700 : TS.w500)
                            .size(13.sf)
                            .col(AppTheme.inkBlack),
                      ),
                      '• ${zone.commune}'
                          .styledText(
                            TS.w400.size(12.sf).col(AppTheme.ash),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                          .flexible(),
                    ].row(spacing: 6.sx, crossAxisAlignment: .center).expanded(),
                    if (isSelected)
                      'Actuel'.styledText(
                        TS.w600.size(11.sf).col(AppTheme.inkBlack),
                      ),
                  ]
                  .row(
                    mainAxisAlignment: .spaceBetween,
                    crossAxisAlignment: .center,
                    spacing: 8.sx,
                  )
                  .withPadding(horizontal: 12.sx, vertical: 9.sy)
                  .fastBox(
                    color: isSelected ? AppTheme.neutralSurface : transparent,
                    borderRadius: 12.autoCircular,
                  )
                  .onTap(() {
                    controller.setZone(zone.name);
                    context.back();
                  })
                  .withPadding(bottom: 2.sy);
            }),
        ].column(mainAxisSize: .min, crossAxisAlignment: .stretch);
      }),
    ].column(mainAxisSize: .min, crossAxisAlignment: .stretch);
  }
}
