import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/controllers/alert_controller.dart';
import 'package:coupurebj/stores/alert_store.dart';

class AppToast extends StatelessWidget {
  const AppToast({super.key});

  @override
  Widget build(BuildContext context) {
    final alertStore = AlertStore.instance;
    final alertController = AlertController.instance;

    return Rxb(() {
      final message = alertStore.toastMessage.value;
      final isVisible = message != null && message.isNotEmpty;

      return IgnorePointer(
        ignoring: !isVisible,
        child: AnimatedSlide(
          offset: isVisible ? Offset.zero : const Offset(0, -0.35),
          duration: 260.ms,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: isVisible ? 1 : 0,
            duration: 220.ms,
            child: [
                  Svg('check', size: 16.sf, color: white),
                  (message ?? '')
                      .styledText(TS.w500.size(12.sf).col(white))
                      .expanded(),
                ]
                .row(spacing: 8.sx, crossAxisAlignment: .center)
                .withPadding(horizontal: 16.sx, vertical: 12.sy)
                .container(
                  color: AppTheme.forestGreen,
                  borderRadius: 12.autoCircular,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.inkBlack.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                )
                .onTap(alertController.dismissToast),
          ),
        ),
      );
    });
  }
}
