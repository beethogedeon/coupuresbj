import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/alert_controller.dart';
import 'package:coupurebj/models/toast_data.dart';
import 'package:coupurebj/stores/alert_store.dart';

class AppToast extends StatelessWidget {
  final ToastPosition? position;
  final double? topOffset;
  final double? bottomOffset;

  const AppToast({
    super.key,
    this.position,
    this.topOffset,
    this.bottomOffset,
  });

  Color _backgroundFor(ToastType type) => switch (type) {
    ToastType.success => AppTheme.forestGreen,
    ToastType.error => AppTheme.alertRed,
    ToastType.info => AppTheme.inkBlack,
  };

  Widget _iconFor(ToastType type) => switch (type) {
    ToastType.success => Svg('check', size: 16.sf, color: white),
    ToastType.error => Svg('close', size: 15.sf, color: white),
    ToastType.info => Icon(
      Icons.info_outline_rounded,
      size: 17.sf,
      color: white,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final alertStore = AlertStore.instance;
    final alertController = AlertController.instance;

    return Rxb(() {
      final data = alertStore.toast.value;
      final isVisible = data != null && data.message.isNotEmpty;
      final activePosition = position ?? data?.position ?? ToastPosition.top;
      final isBottom = activePosition == ToastPosition.bottom;
      final type = data?.type ?? ToastType.info;

      return IgnorePointer(
        ignoring: !isVisible,
        child: Align(
          alignment: isBottom ? Alignment.bottomCenter : Alignment.topCenter,
          child: AnimatedSlide(
            offset: isVisible
                ? Offset.zero
                : Offset(0, isBottom ? 0.35 : -0.35),
            duration: 260.ms,
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: isVisible ? 1 : 0,
              duration: 220.ms,
              child: [
                    _iconFor(type),
                    (data?.message ?? '')
                        .styledText(TS.w500.size(12.sf).col(white))
                        .expanded(),
                  ]
                  .row(spacing: 10.sx, crossAxisAlignment: .center)
                  .withPadding(horizontal: 16.sx, vertical: 13.sy)
                  .container(
                    color: _backgroundFor(type),
                    borderRadius: 16.autoCircular,
                    boxShadow: [
                      BoxShadow(
                        color: black.withValues(alpha: 0.2),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  )
                  .onTap(alertController.dismissToast)
                  .withPadding(
                    left: 16.sx,
                    right: 16.sx,
                    top: isBottom
                        ? 0
                        : (topOffset ?? context.padding.top + 12.sy),
                    bottom: isBottom
                        ? (bottomOffset ?? context.padding.bottom + 84.sy)
                        : 0,
                  ),
            ),
          ),
        ),
      );
    });
  }
}
