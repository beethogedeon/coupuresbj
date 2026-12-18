enum ToastType { info, success, error }

enum ToastPosition { top, bottom }

class ToastData {
  final String message;
  final ToastType type;
  final ToastPosition position;

  const ToastData({
    required this.message,
    this.type = ToastType.info,
    this.position = ToastPosition.top,
  });
}
