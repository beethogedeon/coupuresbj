import 'package:coupurebj/barrel.dart';
import 'package:coupurebj/repositories/mock_outage_repository.dart';
import 'package:coupurebj/repositories/outage_repository.dart';
import 'package:coupurebj/views/main_shell_view.dart';

import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FastAnimate.init();
  await StorageService.init();

  // Remplacer par ApiOutageRepository() lorsque le backend sera prêt.
  ReactiveDependency.inject<OutageRepository>(MockOutageRepository());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoScale(
      designWidth: 390,
      designHeight: 844,
      minFontScale: 0.85,
      maxFontScale: 1.3,
      child: MaterialApp(
        title: 'Coupure BJ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const MainShellView(),
      ),
    );
  }
}
