import 'package:flutter_reactive/flutter_reactive.dart';
import '../services/storage_service.dart';

class HomeStore extends ReactiveDependency {
  final counter = 0.rx;
  final title = 'Flutter MVC + Store'.rx;

  @override
  void onCreate() {
    counter.value = StorageService.getInt('counter') ?? 0;
  }

  void saveCounter() {
    StorageService.setInt('counter', counter.value);
  }
}
