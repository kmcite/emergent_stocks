# emergent_stocks

Flutter app for your **medicine bag**: what you carry daily, **expiry dates**, and **emergency** meds (EpiPen, nitro, etc.). Data is stored locally in the shared on-device SQLite database via the `shared_database` package; theme uses a **liquid glass** look (translucent panels, selective backdrop blur on overlays).

This document doubles as the **project conventions** reference for new work in this repo.

---

## Stack

| Layer | Choice |
| --- | --- |
| SDK | Dart `^3.13.0` (primary constructors, `this { }` initializer blocks) |
| UI | Flutter Material 3, global font **SUSE Mono** |
| Persistence | `shared_database` (shared on-device SQLite, JSON collections); small settings via its preferences API |
| Routing | Custom `AppRouter` (`lib/utils/router.dart`) + `MaterialApp.router` |
| Modals | `context.pushDialog` (utils/navigation.dart, wraps `showDialog`) |
| State | In-house **signals** + **providers** (not Riverpod/Bloc) |

---

## Directory layout

```
lib/
  main.dart              # WidgetsFlutterBinding, ProviderScope, Application
  domain/
    models/              # Plain Dart models with toJson/fromJson
    repositories/        # StocksRepository, DispenseRepository (data access + signals)
  services/              # DatabaseService (shared_database wrapper)
  business/              # Form/UI “managers” + top-level *Provider declarations
  ui/                    # Screens and dialogs (active UI layer)
  utils/
    core.dart            # Signal, SignalConsumer (reactive graph)
    provider.dart        # ProviderScope, provider(), context(provider)
    collections.dart     # ListSignal
    router.dart          # AppRouter, page stack
    navigation.dart      # router provider + push/pop (pages vs dialogs)
```

**Screens:** `dashboard_screen`, `medicine_bag_screen`, `settings_screen`, `stock_details_screen`; dialogs for add, edit, dispense, delete.

---

## Architecture (current direction)

### Bootstrap

1. `main()` wraps the app in `ProviderScope` (optionally with `overrides` for `LazyProvider`s).
2. `Application` extends `SignalConsumer` and builds `MaterialApp.router` with `routerConfig: router(context)` and theme from `settingsProvider`.

### Dependency injection — `provider.dart`

- Declare dependencies as top-level finals: `final stocksRepositoryProvider = provider((f) => StocksRepository(databaseServiceProvider(f)));`
- Read in widgets: `context(stocksRepositoryProvider)` or `stocksRepositoryProvider(context)` (same API).
- One cached instance per provider per `ProviderScope`.
- Services like `DatabaseService` are created through providers, not global singletons.

Naming: **`<feature>Provider`** for the `Provider` token; **`<Feature>Manager`** for the implementation class in `business/` (repositories in `domain/repositories/` use `<Feature>Repository`).

### Reactive UI — `core.dart`

- **`Signal<T>`** — writable cell; read with `signal()` or `.value`; use `.set` / `.state =` in callbacks.
- **`ListSignal`** — reactive list (`lib/utils/collections.dart`).
- **`SignalConsumer`** — base class for widgets that should rebuild when signals read **during `build`** change.

**Rules:**

- Read signals only in `build()` (or code `build` calls directly). Do not read signals inside `ListView.itemBuilder`, dialog builders, or other lazy callbacks without passing values from `build`.
- Prefer signals for form state and lists the UI binds to (see `NewStockManager`, `StocksRepository`, `SettingsManager`).

### Routing — pages and dialogs

| Action | API | Import |
| --- | --- | --- |
| Full-screen pages | `context.push(StockDetailsScreen(...))`, `context.pop()` | `emergent_stocks/utils/navigation.dart` |
| Dialogs / sheets | `context.pushDialog(MyDialog())`, `context.pop()` | `emergent_stocks/utils/navigation.dart` |

`navigation.dart` (app) delegates `pop` to the modal route when not on the root page route, otherwise to `AppRouter`.

- Routable pages extend **`SignalConsumer`** and are pushed onto the custom stack.
- Home is `DashboardScreen`; `MedicineBagScreen` is the combined inventory + audit list (`lib/ui/medicine_bag_screen.dart`).
- Route guards and `onExitAttempt` hooks are scaffolded in comments for future auth/exit flows.

### Data — `DatabaseService`

- Wraps `SharedDatabase` (`sharedDatabaseProvider`, opened in `main()`).
- Two collections: `stocks` and `dispenses`; each record is a JSON document with a string id.
- Writes are async (`putStock`, `removeStock`, `putDispense`); reads stream via `watchStocks()` / `watchDispenses()`, which poll the shared database and feed the managers' `ListSignal`s.
- Small settings (e.g. theme) go through `SharedDatabase.getPreference` / `setPreference` — see `SettingsManager`.

### Models

- Plain Dart classes in `lib/domain/models/` with `toJson()` / `fromJson()` and a `String id` assigned on first save.
- Example: `EmergentStock` — `name`, `genericName`, `strength`, `count`, `expiryDateMs`, `forEmergency`, `notes`.
- UI theme: `lib/ui/theme/liquid_glass.dart` — gradients, semi-transparent surfaces, hairline borders, and selective `BackdropFilter` blur (`GlassPanel.blur`, enabled on dialogs).

---

## UI conventions

- **Screens**: `*_screen.dart`, `Scaffold` + `AppBar`, extend `SignalConsumer`.
- **Dialogs**: `*_dialog.dart`, `Dialog` or `AlertDialog`, rounded corners (~16), max width ~400 for forms; open with `pushDialog`.
- **Theming**: use `Theme.of(context)` / `colorScheme`; avoid hard-coded colors except intentional status chips (e.g. stock level).
- **Layout**: `Column`/`Row` with **`spacing`** where appropriate; padding often `12`–`24`.
- **Forms**: required fields marked with `*`; validation errors as nullable getters (`countError`) shown only after non-empty input where applicable; primary action disabled until `isValid` / `isNewStockValid`.
- **Private widgets**: prefix with `_` in the same file for sections and tiles.
- **Imports**: `package:emergent_stocks/...` for cross-library references.

---

## Business layer conventions

- Managers receive dependencies via **constructor** (often `final` primary constructor params).
- Side effects on construction: `this { _db.watchStocks().listen(stocks.set); }` pattern in `StocksRepository`.
- Persist changes only through `DatabaseService` / `StocksRepository.putStock` / `updateStock` / `removeStock` — keep widgets thin. Mutations are `Future`s; await them when ordering matters (e.g. dispense), otherwise let them run.
- Callback hooks like `onStockSaved`, `onFormCleared` for navigation after save (typically `context.pop`).

---

## Code style & tooling

- **Lints**: `package:flutter_lints/flutter.yaml` via `analysis_options.yaml`.
- **Formatter**: `trailing_commas: preserve`.
- Several analyzer rules are relaxed project-wide (`avoid_print`, `constant_identifier_names`, etc.).
- **Comments**: explain non-obvious reactive, routing, or lifecycle behavior (see existing files); avoid noise.

---

## Local path dependencies

`pubspec.yaml` references sibling/local packages:

```yaml
shared_database:
  path: C://Users//Adn//Desktop//next_generation//shared_database
```

Keep `shared_database` at that location (or update the path) when resolving dependencies.

---

## Run & build

```bash
flutter pub get
flutter run
flutter analyze
```

Targets include **Windows** (evidence in build output); standard Flutter platform folders are present.

### App icon & splash

Source art lives in `assets/branding/` (`app_icon.svg`, rasterized `app_icon.png` and `splash_icon.png`). Colors: background `#141A33`, accent `#64D2FF`.

After changing branding assets, regenerate platform assets:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

`flutter_native_splash` covers **Android** (including Android 12) and **web** (`web/index.html` + `web/splash/`). **Windows** uses the generated `app_icon.ico` and a startup window fill matching the splash background (`win32_window.cpp`).

---

## Working agreement (for follow-up tasks)

1. Match existing layering: `domain/models` → `domain/repositories` + `services` → `business` → `ui` (`SignalConsumer`).
2. Use the custom router (`utils/navigation.dart`) for pages and dialogs.
3. Keep models as plain JSON-serializable classes; `DatabaseService` owns collection names.
4. Do not revive `lib/features/` or LocatorScope unless explicitly migrating the whole app.
5. Keep diffs focused; mirror naming and patterns in the nearest similar file (`new_stock_dialog.dart` / `NewStockManager` are good references for new forms).
