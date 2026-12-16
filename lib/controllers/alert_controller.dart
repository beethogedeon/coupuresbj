import 'dart:async';

import 'package:flutter_reactive/flutter_reactive.dart';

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
    showToast(
      _store.alertsEnabled.value
          ? 'Alertes activées pour votre zone.'
          : 'Alertes mises en pause.',
    );
  }

  void setThreshold(int threshold) {
    _store.alertThreshold.set(threshold);
    _store.persist();
    showToast('Seuil mis à jour : $threshold ${threshold > 1 ? 'voisins' : 'voisin'}.');
  }

  void showToast(String message) {
    _toastTimer?.cancel();
    _store.toastMessage.set(message);
    _toastTimer = Timer(const Duration(milliseconds: 2800), () {
      _store.toastMessage.set(null);
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    _store.toastMessage.set(null);
  }

  @override
  void onDispose() {
    _toastTimer?.cancel();
  }
}
