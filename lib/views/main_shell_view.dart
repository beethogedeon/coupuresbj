import 'package:coupurebj/widgets/svg.dart';
import 'package:material_ui/material_ui.dart';

/// Coquille principale de l'application avec la barre de navigation inférieure.
class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  int _currentIndex = 0;

  static const _tabTitles = <String>['Carte', 'Zone', 'Mes alertes'];

  @override
  Widget build(BuildContext context) {
    final showReportCta = _currentIndex != 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'coupure.bj',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _tabTitles
            .map((title) => Center(child: Text(title)))
            .toList(),
      ),
      floatingActionButton: showReportCta
          ? FloatingActionButton.extended(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text(
                'Signaler une coupure',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Svg('map_tab'),
            selectedIcon: Icon(Icons.map),
            label: 'Carte',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: 'Zone',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Mes alertes',
          ),
        ],
      ),
    );
  }
}
