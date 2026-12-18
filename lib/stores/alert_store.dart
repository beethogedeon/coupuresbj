import 'package:flutter_reactive/flutter_reactive.dart';

import '../models/toast_data.dart';
import '../services/storage_service.dart';

class AlertStore extends ReactiveDependency {
  static AlertStore get instance => AlertStore().dep;

  static const _enabledKey = 'coupurebj_alerts_enabled';
  static const _thresholdKey = 'coupurebj_alert_threshold';

  final alertsEnabled = true.rx;
  final alertThreshold = 3.rx;
  final toast = ReactiveN<ToastData>(null, false);

  @override
  void onCreate() {
    alertsEnabled.set(StorageService.getBool(_enabledKey) ?? true);
    alertThreshold.set(StorageService.getInt(_thresholdKey) ?? 3);
  }

  String get thresholdDescription {
    final t = alertThreshold.value;
    return 'Prévenir dès que $t ${t > 1 ? 'voisins signalent' : 'voisin signale'}';
  }

  Future<void> persist() async {
    await StorageService.setBool(_enabledKey, alertsEnabled.value);
    await StorageService.setInt(_thresholdKey, alertThreshold.value);
  }
}
