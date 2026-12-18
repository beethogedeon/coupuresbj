import 'dart:async';

import 'package:flutter_reactive/flutter_reactive.dart';

import '../models/toast_data.dart';
import '../stores/alert_store.dart';

class AlertController extends ReactiveDependency {
  static AlertController get instance => AlertController().dep;

  AlertStore get _store => AlertStore.instance;

  Timer? _toastTimer;

  void toggleAlerts([bool? value]) {
    if (value != null) {
      _store.alertsEnabled.set(value);
    } else {
      _store.alertsEnabled.toggle();
    }
    _store.persist();
    if (_store.alertsEnabled.value) {
      showSuccess('Alertes activées pour votre zone.');
    } else {
      showInfo('Alertes mises en pause.');
    }
  }

  void setThreshold(int threshold) {
    _store.alertThreshold.set(threshold);
    _store.persist();
    showInfo(
      'Seuil mis à jour : $threshold ${threshold > 1 ? 'voisins' : 'voisin'}.',
    );
  }

  void showToast(
    String message, {
    ToastType type = ToastType.info,
    ToastPosition position = ToastPosition.top,
    Duration duration = const Duration(milliseconds: 2800),
  }) {
    _toastTimer?.cancel();
    _store.toast.set(
      ToastData(message: message, type: type, position: position),
    );
    _toastTimer = Timer(duration, () {
      _store.toast.set(null);
    });
  }

  void showSuccess(
    String message, {
    ToastPosition position = ToastPosition.top,
  }) {
    showToast(message, type: ToastType.success, position: position);
  }

  void showError(
    String message, {
    ToastPosition position = ToastPosition.top,
  }) {
    showToast(message, type: ToastType.error, position: position);
  }

  void showInfo(
    String message, {
    ToastPosition position = ToastPosition.top,
  }) {
    showToast(message, type: ToastType.info, position: position);
  }

  void dismissToast() {
    _toastTimer?.cancel();
    _store.toast.set(null);
  }

  @override
  void onDispose() {
    _toastTimer?.cancel();
  }
}
