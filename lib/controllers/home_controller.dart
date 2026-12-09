import 'package:flutter_reactive/flutter_reactive.dart';
import '../stores/home_store.dart';

class HomeController {
  final HomeStore store = HomeStore().dep;

  int get counterValue => store.counter.value;
  Reactive<int> get counter => store.counter;

  void increment() {
    store.counter.increment();
    store.saveCounter();
  }

  void decrement() {
    if (store.counter.value > 0) {
      store.counter.decrement();
      store.saveCounter();
    }
  }

  void reset() {
    store.counter.value = 0;
    store.saveCounter();
  }
}
