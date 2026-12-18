# Architecture & Guide Développeur — Coupure BJ

Bienvenue sur le projet **Coupure BJ** (signalement citoyen des coupures d'électricité **SBEE** et d'eau **SONEB** au Bénin).
Ce document explique l'organisation du code, la gestion d'état réactive, le flux des données et la manière de brancher la future API backend.

---

## 1. Arborescence du projet (`lib/`)

```text
lib/
├── main.dart                         # Point d'entrée, initialisation et injection du Repository
├── barrel.dart                       # Exports centralisés (packages UI, thème, Svg)
├── theme/
│   └── app_theme.dart                # Palette de couleurs, typographie DMSans et ThemeData
├── models/                           # Modèles de données purs (immuables, JSON-ready)
│   ├── outage_report.dart            # OutageReport + enums (OutageType, OutageStatus, OutageSort...)
│   ├── zone_status.dart              # ZoneInfo + ZoneStatus + ZoneFilter
│   └── toast_data.dart               # ToastData + ToastType (info/success/error) + ToastPosition
├── repositories/                     # Couche d'abstraction des données (Mock ↔ API)
│   ├── outage_repository.dart        # Interface abstraite OutageRepository
│   └── mock_outage_repository.dart   # Implémentation locale actuelle (mock + SharedPreferences)
├── services/                         # Accès bas niveau (stockage local, GPS, seed)
│   ├── storage_service.dart          # Wrapper SharedPreferences
│   ├── outage_service.dart           # Données initiales, coordonnées zones, sérialisation JSON
│   └── location_service.dart         # Géolocalisation via geolocator
├── stores/                           # État global réactif (source unique de vérité)
│   ├── outage_store.dart             # Signalements, filtres, tri, zone active, position GPS
│   └── alert_store.dart              # Préférences d'alertes, seuil, toast actif
├── controllers/                      # Logique métier & mutations d'état
│   ├── outage_controller.dart        # Actions sur les signalements, la carte et les zones
│   └── alert_controller.dart         # Actions sur les alertes et l'affichage des toasts
├── views/                            # Pages principales de l'application
│   ├── main_shell_view.dart          # Coquille principale + dock flottant à 4 onglets
│   ├── map_feed_view.dart            # Onglet 1 : Carte OpenStreetMap + tiroir glissant
│   ├── live_report_view.dart         # Onglet 2 : Direct (carrousel + recherche + flux compact)
│   ├── zones_view.dart               # Onglet 3 : État par zone & quartiers suivis
│   ├── alerts_view.dart              # Onglet 4 : Mes alertes & contributions
│   └── report_detail_view.dart       # Page plein écran de détail et timeline d'un signalement
└── widgets/                          # Composants UI réutilisables
    ├── app_bottom_sheet.dart         # Tiroir modal générique (AppBottomSheet.show)
    ├── app_toast.dart                # Toast configurable (top/bottom, info/success/error)
    ├── auto_image_carousel.dart      # Carrousel plein écran infini automatique
    ├── outage_map.dart               # Carte interactive flutter_map + marqueurs
    ├── outage_card.dart              # Carte compacte d'un signalement
    ├── status_badge.dart             # Indicateur textuel de statut (En cours / Résolu / Perturbé)
    ├── report_bottom_sheet.dart      # Formulaire modal de signalement
    ├── zone_selector_sheet.dart      # Sélecteur modal de zone + bouton GPS
    └── svg.dart                      # Helper Svg('nom') basé sur flutter_svg
```

---

## 2. Packages structurants

L'application évite au maximum le code Flutter verbeux en s'appuyant sur les packages suivants (ré-exportés dans `lib/barrel.dart`) :

| Package | Rôle dans le projet | Exemples d'utilisation |
| :--- | :--- | :--- |
| **`flutter_reactive`** | Gestion d'état réactive sans `setState()` | `0.rx`, `ReactiveN<T>()`, `Rxb(() => ...)`, `ReactiveDependency` (`.dep`) |
| **`flutter_extended`** | Extensions fluides sur les widgets, textes, listes et `BuildContext` | `.styledText(TS.w700.size(14.sf))`, `.row()`, `.column()`, `.container()`, `.withPadding()`, `.onTap()`, `context.goTo()`, `context.back()`, `context.showModalSheet()` |
| **`flutter_autoscaler`** | Mise à l'échelle automatique (design de référence `390x844`) | `.sx`, `.sy`, `.sf`, `.sr`, `.autoGap`, `.autoCircular` |
| **`fast_animate`** | Micro-animations et transitions fluides | `.fastBox()`, `.fastPressable()`, `.fastSlideIn()`, `.fastFadeIn()`, `FastCounter` |
| **`flutter_svg`** | Icônes vectorielles légères depuis `assets/svg/` | `Svg('broadcast', size: 18.sf, color: white)` |
| **`flutter_map` + `latlong2`** | Carte OpenStreetMap réelle sans clé API | `FlutterMap`, `TileLayer`, `MarkerLayer` |
| **`geolocator`** | Récupération de la position GPS utilisateur | `LocationService.getCurrentLocation()` |

---

## 3. Architecture MVC + Repository

Le flux de données est **unidirectionnel** :

```text
┌───────────────────┐     appelle une action     ┌────────────────────┐
│  Views / Widgets  │ ─────────────────────────▶ │    Controllers     │
│  (Map, Direct...) │                            │ (OutageController) │
└───────────────────┘                            └─────────┬──────────┘
          ▲                                                │
          │ Rxb(() => ...)                                 │ appelle async
          │ rebuild ciblé                                  ▼
┌─────────┴─────────┐     met à jour l'état      ┌────────────────────┐
│      Stores       │ ◀───────────────────────── │    Repositories    │
│   (OutageStore)   │                            │ (OutageRepository) │
└───────────────────┘                            └─────────┬──────────┘
                                                           │
                                                           ▼
                                                 ┌────────────────────┐
                                                 │  Services / API    │
                                                 │ (Mock / HTTP / GPS)│
                                                 └────────────────────┘
```

### Rôle de chaque couche

1. **Models (`lib/models/`)**
   - Objets Dart purs, immuables, dotés de `copyWith`, `toJson` et `fromJson`.
   - Aucune dépendance à l'UI.

2. **Stores (`lib/stores/`)**
   - Héritent de `ReactiveDependency` et sont accessibles globalement via `OutageStore.instance` ou `AlertStore.instance`.
   - Contiennent uniquement les **données réactives** (`.rx`, `.rxNonStrict`, `ReactiveN`) et les **getters calculés** (`filteredReports`, `sortedFilteredReports`, `allZoneStats`, `myContributions`).
   - Les vues ne modifient jamais un Store directement : elles le lisent.

3. **Controllers (`lib/controllers/`)**
   - Contiennent toute la **logique métier** : créer un signalement, confirmer/contester, changer de zone, trier, déclencher le GPS ou afficher un toast.
   - Ils appellent le `OutageRepository`, mettent à jour le `OutageStore`, puis déclenchent les retours utilisateur via `AlertController`.

4. **Repositories (`lib/repositories/`)**
   - Interface abstraite `OutageRepository` qui masque complètement la provenance des données (mocks locaux aujourd'hui, API REST demain).

5. **Services (`lib/services/`)**
   - Briques techniques autonomes (`StorageService` pour `SharedPreferences`, `LocationService` pour le GPS, `OutageService` pour le seed initial et les coordonnées de référence).

6. **Views & Widgets (`lib/views/`, `lib/widgets/`)**
   - Responsables uniquement de l'affichage et de la transmission des interactions au Controller.

---

## 4. Fonctionnement de la gestion d'état

### Zéro `setState()`
Toute l'application repose sur `flutter_reactive` :

- **État global partagé** : stocké dans `OutageStore` et `AlertStore` (`ReactiveDependency`).
  - Dès qu'une action modifie `OutageStore.instance.reports`, **tous** les écrans qui lisent ce store (`MapFeedView`, `LiveReportView`, `ZonesView`, `AlertsView`, `ReportDetailView`) se mettent à jour automatiquement et instantanément.
- **État local d'une vue** : pour les états strictement liés à un widget (ex. onglet actif `_currentIndex = 0.rx` dans `MainShellView`, texte de recherche `_query = ''.rx` dans `LiveReportView` ou `ZoneSelectorSheet`), on utilise une variable `.rx` locale lue dans un `Rxb(() => ...)`.
- **Rebuilds ciblés** : seul le sous-arbre enveloppé dans `Rxb(...)` qui lit une variable `.rx` modifiée est reconstruit.

### Exemple concret : parcours complet d'un signalement

1. L'utilisateur appuie sur **« Signaler une coupure »** → ouvre `ReportBottomSheet.show(context)`.
2. Il choisit `Électricité`, une zone, une note optionnelle, puis valide.
3. Le formulaire appelle `OutageController.instance.addReport(...)`.
4. `OutageController` appelle `await _repository.createReport(...)`.
5. `MockOutageRepository` crée l'`OutageReport` et le persiste en local via `OutageService.saveReports(...)`.
6. `OutageController` insère le nouveau signalement dans `OutageStore.instance.reports`, centre la carte via `mapFocusTarget` et appelle `AlertController.instance.showSuccess(...)`.
7. Tous les `Rxb(...)` abonnés se reconstruisent automatiquement :
   - Un nouveau marqueur apparaît sur `OutageMap`.
   - Les compteurs (`Coupures actuelles`, `Zones perturbées`, `Vos contributions`) s'incrémentent.
   - Le toast vert de succès s'affiche via `AppToast`.

---

## 5. Composants réutilisables clés

### Bottom Sheet générique (`AppBottomSheet`)
```dart
AppBottomSheet.show(
  context,
  title: 'Mon titre',
  subtitle: 'Sous-titre optionnel',
  child: MonContenuWidget(),
);
```

### Toast configurable (`AppToast` + `AlertController`)
Trois styles (`info` noir par défaut, `success` vert + icône check, `error` rouge + icône croix) et deux positions (`ToastPosition.top` ou `ToastPosition.bottom`) :
```dart
AlertController.instance.showSuccess('Signalement publié.');
AlertController.instance.showError(
  'Impossible de récupérer votre position.',
  position: ToastPosition.bottom,
);
AlertController.instance.showInfo('Zone mise à jour.');
```

---

## 6. Connexion à la future API Backend

L'application est déjà structurée pour passer des **mocks** à une **API réelle** sans modifier aucune vue, aucun store ni aucun contrôleur.

### Étape 1 : Créer `lib/repositories/api_outage_repository.dart`

Implémentez simplement l'interface `OutageRepository` avec votre client HTTP (`http` ou `dio`) :

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/outage_report.dart';
import '../models/zone_status.dart';
import '../services/outage_service.dart';
import 'outage_repository.dart';

class ApiOutageRepository implements OutageRepository {
  final String baseUrl;
  final http.Client _client;

  ApiOutageRepository({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<List<OutageReport>> fetchReports() async {
    final res = await _client.get(Uri.parse('$baseUrl/reports'));
    final data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => OutageReport.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<OutageReport> createReport({
    required OutageType type,
    required String zone,
    required String note,
    required double lat,
    required double lng,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/reports'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'type': type.name,
        'zone': zone,
        'note': note,
        'lat': lat,
        'lng': lng,
      }),
    );
    return OutageReport.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<OutageReport?> toggleConfirm(int reportId) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/reports/$reportId/confirm'),
    );
    return OutageReport.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<OutageReport?> toggleDispute(int reportId) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/reports/$reportId/dispute'),
    );
    return OutageReport.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<OutageReport?> updateStatus(int reportId, OutageStatus status) async {
    final res = await _client.patch(
      Uri.parse('$baseUrl/reports/$reportId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status.name}),
    );
    return OutageReport.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<List<ZoneInfo>> fetchZones() async => OutageService.zones;

  @override
  Future<String> loadCurrentZone() async => OutageService.loadCurrentZone();

  @override
  Future<void> saveCurrentZone(String zone) =>
      OutageService.saveCurrentZone(zone);
}
```

### Étape 2 : Changer **une seule ligne** dans `lib/main.dart`

```dart
// Avant (mocks locaux)
ReactiveDependency.inject<OutageRepository>(MockOutageRepository());

// Après (API en production)
ReactiveDependency.inject<OutageRepository>(
  ApiOutageRepository(baseUrl: 'https://api.coupure.bj/v1'),
);
```

### Endpoints API recommandés

| Méthode | Endpoint | Rôle |
| :--- | :--- | :--- |
| `GET` | `/v1/reports` | Récupérer la liste des signalements |
| `POST` | `/v1/reports` | Créer un nouveau signalement |
| `POST` | `/v1/reports/:id/confirm` | Confirmer (« Moi aussi ») |
| `POST` | `/v1/reports/:id/dispute` | Signaler le rétablissement dans son secteur |
| `PATCH` | `/v1/reports/:id/status` | Marquer résolu ou réouvrir |
| `GET` | `/v1/zones` | Récupérer la liste dynamique des quartiers |

> **Astuce** : `OutageStore.isLoading` est déjà en place pour afficher un état de chargement (`FastShimmer` ou loader) lors des futurs appels réseau, et `OutageController.refresh()` permet de brancher un `RefreshIndicator` en une ligne.
