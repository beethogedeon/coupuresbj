import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/outage_controller.dart';
import 'package:coupurebj/models/outage_report.dart';
import 'package:coupurebj/stores/outage_store.dart';
import 'package:coupurebj/widgets/app_toast.dart';
import 'package:coupurebj/widgets/status_badge.dart';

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
              _DetailBanner(item: item),
              _DetailContent(item: item)
                  .scrollable(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.sx,
                      vertical: 16.sy,
                    ),
                  )
                  .expanded(),
              _DetailActions(item: item, controller: controller),
            ].column(crossAxisAlignment: .stretch);
          }),
          const AppToast().positioned(
            top: context.padding.top + 12.sy,
            left: 20.sx,
            right: 20.sx,
          ),
        ],
      ),
    );
  }
}

class _DetailBanner extends StatelessWidget {
  final OutageReport item;

  const _DetailBanner({required this.item});

  @override
  Widget build(BuildContext context) {
    return [
          [
            [
                  Svg('chevron_left', size: 16.sf, color: AppTheme.forestGreen),
                  'Retour'.styledText(
                    TS.w500.size(12.sf).col(AppTheme.forestGreen),
                  ),
                ]
                .row(mainAxisSize: .min, spacing: 4.sx, crossAxisAlignment: .center)
                .withPadding(horizontal: 10.sx, vertical: 7.sy)
                .container(
                  color: white,
                  borderRadius: 12.autoCircular,
                  border: Border.all(color: AppTheme.line),
                )
                .onTap(() => context.back())
                .fastPressable(),
            StatusBadge.fromStatus(item.status),
          ].row(mainAxisAlignment: .spaceBetween, crossAxisAlignment: .center),
          14.autoGap,
          [
            Svg(item.svgIcon, size: 18.sf, color: white)
                .center()
                .container(
                  width: 40.sr,
                  height: 40.sr,
                  color: AppTheme.forestGreen,
                  borderRadius: 12.autoCircular,
                ),
            [
              [
                item.zone
                    .styledText(
                      TS.w700.size(17.sf).col(AppTheme.forestGreen),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                    .flexible(),
                if (item.isMine)
                  'Vous'
                      .styledText(TS.w500.size(9.sf).col(white))
                      .withPadding(horizontal: 6.sx, vertical: 2.sy)
                      .container(
                        color: AppTheme.forestGreen,
                        borderRadius: 4.autoCircular,
                      ),
              ].row(spacing: 6.sx, crossAxisAlignment: .center),
              3.autoGap,
              "${item.typeLabel} • Aujourd'hui à ${item.exactTime} (${item.timeAgo})"
                  .styledText(TS.w400.size(12.sf).col(AppTheme.slate)),
            ].column(crossAxisAlignment: .start).expanded(),
          ].row(spacing: 12.sx, crossAxisAlignment: .center),
        ]
        .column(crossAxisAlignment: .stretch)
        .withPadding(
          top: context.padding.top + 12.sy,
          left: 20.sx,
          right: 20.sx,
          bottom: 16.sy,
        )
        .container(
          color: AppTheme.surfaceTint,
          border: const Border(bottom: BorderSide(color: AppTheme.line)),
        );
  }
}

class _DetailContent extends StatelessWidget {
  final OutageReport item;

  const _DetailContent({required this.item});

  @override
  Widget build(BuildContext context) {
    final events = <Widget>[
      _TimelineStep(
        dotColor: AppTheme.forestGreen,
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
              3.autoGap,
              item.note.styledText(
                TS.w400.size(13.sf).col(AppTheme.forestGreen).withHeight(1.5),
              ),
            ]
            .column(crossAxisAlignment: .start)
            .withPadding(left: 12.sx, vertical: 2.sy)
            .container(
              border: const Border(
                left: BorderSide(color: AppTheme.forestGreen, width: 2),
              ),
            )
            .fastFadeIn(),
        18.autoGap,
        shrink.container(height: 1, color: AppTheme.line),
        18.autoGap,
      ],
      "CE QUI S'EST PASSÉ".styledText(
        TS.w600.size(12.sf).col(AppTheme.slate).spaceLetter(0.8),
      ),
      16.autoGap,
      Stack(
        children: [
          shrink
              .container(width: 1, color: AppTheme.line)
              .positioned(left: 5.sr, top: 8.sy, bottom: 8.sy),
          events
              .column(crossAxisAlignment: .stretch, spacing: 18.sy)
              .fastFadeIn(delay: 60.ms),
        ],
      ),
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
      shrink
          .container(
            width: 11.sr,
            height: 11.sr,
            color: dotColor,
            shape: BoxShape.circle,
            border: Border.all(color: white, width: 2),
          )
          .withPadding(top: 3.sy),
      [
        title.styledText(
          TS.w500.size(13.sf).col(titleColor ?? AppTheme.forestGreen),
        ),
        2.autoGap,
        subtitle.styledText(TS.w400.size(11.sf).col(AppTheme.ash)),
      ].column(crossAxisAlignment: .start).expanded(),
    ].row(spacing: 12.sx, crossAxisAlignment: .start);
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
          [
                Svg('check', size: 16.sf, color: white),
                item.restoredWord.styledText(TS.w600.size(13.sf).col(white)),
              ]
              .row(mainAxisAlignment: .center, spacing: 8.sx)
              .withPadding(vertical: 13.sy)
              .fastBox(
                color: AppTheme.forestGreen,
                borderRadius: 16.autoCircular,
              )
              .onTap(() => controller.markResolved(item.id))
              .fastPressable(),
          item.stillCutWord
              .styledText(TS.w500.size(13.sf).col(AppTheme.forestGreen))
              .center()
              .withPadding(vertical: 11.sy)
              .fastBox(
                color: AppTheme.surfaceTint,
                borderRadius: 16.autoCircular,
                border: Border.all(color: AppTheme.line),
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
              .styledText(TS.w600.size(13.sf).col(AppTheme.forestGreen))
              .center()
              .withPadding(vertical: 13.sy)
              .fastBox(
                color: AppTheme.surfaceTint,
                borderRadius: 16.autoCircular,
                border: Border.all(color: AppTheme.line),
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
        [
              Svg('check', size: 16.sf, color: white),
              (item.confirmedByMe
                      ? 'Confirmé : toujours coupé'
                      : 'Confirmer : toujours coupé')
                  .styledText(TS.w600.size(13.sf).col(white)),
            ]
            .row(mainAxisAlignment: .center, spacing: 8.sx)
            .withPadding(vertical: 13.sy)
            .fastBox(
              color: AppTheme.forestGreen,
              borderRadius: 16.autoCircular,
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
                    item.disputedByMe ? AppTheme.emerald : AppTheme.forestGreen,
                  ),
            )
            .center()
            .withPadding(vertical: 11.sy)
            .fastBox(
              color: item.disputedByMe
                  ? AppTheme.emeraldBg
                  : AppTheme.surfaceTint,
              borderRadius: 16.autoCircular,
              border: Border.all(
                color: item.disputedByMe
                    ? AppTheme.emeraldDot
                    : AppTheme.line,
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
          border: const Border(top: BorderSide(color: AppTheme.line)),
        );
  }
}
