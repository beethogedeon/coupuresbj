import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/widgets/app_toast.dart';
import 'package:coupurebj/widgets/status_badge.dart';
import 'package:flutter_map/flutter_map.dart';

class ReportDetailView extends StatelessWidget {
  final int reportId;

  const ReportDetailView({super.key, required this.reportId});

  @override
  Widget build(BuildContext context) {
    final store = OutageStore.instance;
    final controller = OutageController.instance;

    return Scaffold(
      backgroundColor: white,
      body: Stack(
        children: [
          Rxb(() {
            final item = store.reportById(reportId);
            if (item == null) {
              return 'Signalement introuvable'
                  .styledText(TS.w500.size(14.sf).col(AppTheme.slate))
                  .center();
            }

            return [
              _DetailHeroMap(item: item),
              _DetailContent(item: item)
                  .scrollable(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.sx,
                      vertical: 14.sy,
                    ),
                  )
                  .expanded(),
              _DetailActions(item: item, controller: controller),
            ].column(crossAxisAlignment: .stretch);
          }),
          const AppToast().positionedFill(),
        ],
      ),
    );
  }
}

class _DetailHeroMap extends StatelessWidget {
  final OutageReport item;

  const _DetailHeroMap({required this.item});

  @override
  Widget build(BuildContext context) {
    final safeTop = context.padding.top;

    return [
      Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: item.location,
              initialZoom: 14.2,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.none,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'bj.coupure.app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: item.location,
                    width: 44.sr,
                    height: 44.sr,
                    child: Svg(item.svgIcon, size: 18.sf, color: white)
                        .center()
                        .container(
                          color: item.isResolved
                              ? AppTheme.emeraldDot
                              : (item.type == OutageType.eau
                                  ? AppTheme.waterBlue
                                  : AppTheme.electricAmber),
                          shape: BoxShape.circle,
                          border: Border.all(color: white, width: 2.5),
                        ),
                  ),
                ],
              ),
            ],
          ).sized(height: 155.sy + safeTop),
          shrink
              .container(
                height: 60.sy,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [white.withValues(alpha: 0.0), white],
                ),
              )
              .positioned(left: 0, right: 0, bottom: 0),
          Svg('chevron_left', size: 18.sf, color: AppTheme.inkBlack)
              .center()
              .container(
                width: 40.sr,
                height: 40.sr,
                color: white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: black.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              )
              .onTap(() => context.back())
              .fastPressable()
              .positioned(top: safeTop + 10.sy, left: 16.sx),
          StatusBadge.fromStatus(item.status)
              .withPadding(horizontal: 12.sx, vertical: 7.sy)
              .container(
                color: white,
                borderRadius: 100.autoCircular,
                boxShadow: [
                  BoxShadow(
                    color: black.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              )
              .positioned(top: safeTop + 12.sy, right: 16.sx),
        ],
      ),
      [
            [
              item.zone
                  .styledText(
                    TS.w700.size(20.sf).col(AppTheme.inkBlack),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                  .flexible(),
              if (item.isMine)
                '• Vous'.styledText(TS.w500.size(12.sf).col(AppTheme.ash)),
            ].row(spacing: 8.sx, crossAxisAlignment: .center),
            3.autoGap,
            "${item.typeLabel} (${item.providerLabel}) • Aujourd'hui à ${item.exactTime} (${item.timeAgo})"
                .styledText(TS.w400.size(12.sf).col(AppTheme.slate)),
          ]
          .column(crossAxisAlignment: .start)
          .withPadding(horizontal: 20.sx, bottom: 12.sy)
          .container(
            color: white,
            border: const Border(bottom: BorderSide(color: Color(0xFFECEEF1))),
          ),
    ].column(crossAxisAlignment: .stretch);
  }
}

class _DetailContent extends StatelessWidget {
  final OutageReport item;

  const _DetailContent({required this.item});

  @override
  Widget build(BuildContext context) {
    final events = <Widget>[
      _TimelineStep(
        dotColor: AppTheme.inkBlack,
        title: item.isMine
            ? 'Vous avez signalé la coupure'
            : 'Un habitant a signalé la coupure',
        subtitle: "Aujourd'hui à ${item.exactTime} • ${item.timeAgo}",
      ),
      if (item.confirmations > 0)
        _TimelineStep(
          dotColor: AppTheme.alertRed,
          title:
              '${item.confirmations} ${item.confirmations > 1 ? 'voisins ont confirmé' : 'voisin a confirmé'} la coupure',
          subtitle:
              'Toujours sans ${item.type == OutageType.eau ? 'eau' : 'courant'}',
        ),
      if (item.disputes > 0)
        _TimelineStep(
          dotColor: AppTheme.slate,
          title:
              "${item.disputes} ${item.disputes > 1 ? 'personnes ont indiqué' : 'personne a indiqué'} que ce n'est pas vrai",
          subtitle: 'Service actif dans leur secteur',
        ),
      if (item.isResolved)
        _TimelineStep(
          dotColor: AppTheme.emeraldDot,
          titleColor: AppTheme.emerald,
          title: item.restoredWord,
          subtitle: "Signalement marqué comme résolu aujourd'hui",
        ),
    ];

    return [
      if (item.note.isNotEmpty) ...[
        [
              'PRÉCISION'.styledText(
                TS.w600.size(10.sf).col(AppTheme.ash).spaceLetter(0.8),
              ),
              4.autoGap,
              item.note.styledText(
                TS.w400.size(13.sf).col(AppTheme.inkBlack).withHeight(1.5),
              ),
            ]
            .column(crossAxisAlignment: .start)
            .withPadding(all: 14.sr)
            .container(
              color: AppTheme.neutralSurface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(22.sr),
                topRight: Radius.circular(22.sr),
                bottomRight: Radius.circular(22.sr),
                bottomLeft: Radius.circular(6.sr),
              ),
            )
            .fastFadeIn(),
        18.autoGap,
      ],
      "CE QUI S'EST PASSÉ".styledText(
        TS.w700.size(12.sf).col(AppTheme.slate).spaceLetter(0.8),
      ),
      16.autoGap,
      events
          .column(crossAxisAlignment: .stretch, spacing: 16.sy)
          .withPadding(left: 14.sx)
          .container(
            border: const Border(
              left: BorderSide(color: AppTheme.line, width: 2),
            ),
          )
          .fastFadeIn(delay: 60.ms),
    ].column(crossAxisAlignment: .stretch);
  }
}

class _TimelineStep extends StatelessWidget {
  final Color dotColor;
  final Color? titleColor;
  final String title;
  final String subtitle;

  const _TimelineStep({
    required this.dotColor,
    this.titleColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return [
      title.styledText(
        TS.w600.size(13.sf).col(titleColor ?? AppTheme.inkBlack),
      ),
      2.autoGap,
      subtitle.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
    ].column(crossAxisAlignment: .start);
  }
}

class _DetailActions extends StatelessWidget {
  final OutageReport item;
  final OutageController controller;

  const _DetailActions({required this.item, required this.controller});

  @override
  Widget build(BuildContext context) {
    final safeBottom = context.padding.bottom;

    final Widget actions;
    if (item.isMine) {
      if (item.isOngoing) {
        actions = [
          "C'est votre signalement. Où en est la situation ?"
              .styledText(TS.w400.size(11.sf).col(AppTheme.slate))
              .center(),
          item.restoredWord
              .styledText(TS.w600.size(14.sf).col(white))
              .center()
              .withPadding(vertical: 15.sy)
              .fastBox(
                color: AppTheme.inkBlack,
                borderRadius: 100.autoCircular,
              )
              .onTap(() => controller.markResolved(item.id))
              .fastPressable(),
          item.stillCutWord
              .styledText(TS.w600.size(13.sf).col(AppTheme.inkBlack))
              .center()
              .withPadding(vertical: 12.sy)
              .fastBox(
                color: const Color(0xFFF3F4F6),
                borderRadius: 100.autoCircular,
              )
              .onTap(controller.keepOngoing)
              .fastPressable(),
        ].column(spacing: 8.sy, crossAxisAlignment: .stretch);
      } else {
        actions = [
          'Vous avez indiqué que ce signalement est résolu.'
              .styledText(TS.w500.size(11.sf).col(AppTheme.emerald))
              .center(),
          "Signaler que c'est encore coupé"
              .styledText(TS.w600.size(13.sf).col(AppTheme.inkBlack))
              .center()
              .withPadding(vertical: 13.sy)
              .fastBox(
                color: const Color(0xFFF3F4F6),
                borderRadius: 100.autoCircular,
              )
              .onTap(() => controller.reopenReport(item.id))
              .fastPressable(),
        ].column(spacing: 8.sy, crossAxisAlignment: .stretch);
      }
    } else {
      actions = [
        'Confirmez la situation dans votre secteur :'
            .styledText(TS.w400.size(11.sf).col(AppTheme.slate))
            .center(),
        (item.confirmedByMe
                ? 'Confirmé : toujours coupé'
                : 'Confirmer : toujours coupé')
            .styledText(TS.w600.size(14.sf).col(white))
            .center()
            .withPadding(vertical: 15.sy)
            .fastBox(
              color: item.confirmedByMe ? AppTheme.inkBlack : AppTheme.alertRed,
              borderRadius: 100.autoCircular,
            )
            .onTap(() => controller.toggleConfirm(item.id))
            .fastPressable(),
        (item.disputedByMe
                ? 'Signalé comme rétabli chez vous'
                : 'Non, ${item.restoredWord.toLowerCase()} ici')
            .styledText(
              (item.disputedByMe ? TS.w600 : TS.w500)
                  .size(13.sf)
                  .col(
                    item.disputedByMe ? AppTheme.emerald : AppTheme.inkBlack,
                  ),
            )
            .center()
            .withPadding(vertical: 12.sy)
            .fastBox(
              color: item.disputedByMe
                  ? AppTheme.emeraldBg
                  : const Color(0xFFF3F4F6),
              borderRadius: 100.autoCircular,
              border: Border.all(
                color: item.disputedByMe
                    ? AppTheme.emeraldDot
                    : transparent,
              ),
            )
            .onTap(() => controller.toggleDispute(item.id))
            .fastPressable(),
      ].column(spacing: 8.sy, crossAxisAlignment: .stretch);
    }

    return actions
        .withPadding(
          top: 14.sy,
          left: 16.sx,
          right: 16.sx,
          bottom: safeBottom + 16.sy,
        )
        .container(
          color: white,
          border: const Border(top: BorderSide(color: Color(0xFFECEEF1))),
        );
  }
}
