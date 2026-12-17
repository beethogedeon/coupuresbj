import 'package:coupurebj/barrel.dart';

class AppBottomSheet extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final bool showCloseButton;
  final EdgeInsetsGeometry? contentPadding;

  const AppBottomSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.showCloseButton = true,
    this.contentPadding,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    String? subtitle,
    required Widget child,
    bool showCloseButton = true,
    bool isDismissible = true,
    bool enableDrag = true,
    bool isScrollControlled = true,
  }) {
    return context.showModalSheet<T>(
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: isScrollControlled,
      backgroundColor: transparent,
      child: AppBottomSheet(
        title: title,
        subtitle: subtitle,
        showCloseButton: showCloseButton,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = context.viewInsets.bottom;
    final safeBottom = context.padding.bottom;

    return [
          shrink.container(
            width: 40.sx,
            height: 4.sy,
            color: const Color(0xFFD1D5DB),
            borderRadius: 100.autoCircular,
          ).center(),
          16.autoGap,
          [
            [
              title.styledText(
                TS.w700.size(17.sf).col(AppTheme.forestGreen),
              ),
              if (subtitle != null) ...[
                2.autoGap,
                subtitle!.styledText(
                  TS.w400.size(12.sf).col(AppTheme.slate),
                ),
              ],
            ].column(crossAxisAlignment: .start).expanded(),
            if (showCloseButton)
              Svg('close', size: 16.sf, color: AppTheme.slate)
                  .withPadding(all: 8.sr)
                  .container(
                    color: AppTheme.surfaceTint,
                    shape: BoxShape.circle,
                  )
                  .onTap(() => context.back())
                  .fastPressable(),
          ].row(crossAxisAlignment: .center, spacing: 12),
          16.autoGap,
          child,
        ]
        .column(mainAxisSize: .min, crossAxisAlignment: .stretch)
        .withPadding(
          top: 12.sy,
          left: 20.sx,
          right: 20.sx,
          bottom: (bottomInset > 0 ? bottomInset : safeBottom) + 24.sy,
        )
        .scrollable()
        .container(
          color: white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.sr)),
          border: const Border(top: BorderSide(color: AppTheme.line)),
          boxShadow: [
            BoxShadow(
              color: black.withValues(alpha: 0.14),
              blurRadius: 32,
              offset: const Offset(0, -8),
            ),
          ],
        )
        .fastSlideIn(
          direction: FastSlideDirection.fromBottom,
          distance: 0.08,
          duration: 240.ms,
        );
  }
}
