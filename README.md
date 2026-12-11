# CaliPlan

CaliPlan is an offline-first calisthenics workout planner for Android and iOS,
built with Flutter (Dart). Browse bodyweight exercises from the public wger API, save
favourites, build weekly workouts with sets and reps, log today's session, and
get a daily training reminder.

**Platforms:** Android + iOS · **Track:** Flutter (Dart) · **Course:** Android Development · **Demo:** 14.12.2026

## Status

Feature complete for the course demo (13 Dec 2026):

- [x] Material 3 stone/terracotta theme, light and dark, Plus Jakarta Sans
- [x] Domain models, `Result<T>`, wger DTOs, mapper and typed API client
- [x] drift schema v1 plus v2 completion logs, DAOs, repositories, DI graph
- [x] Offline-first exercise feed: cache read, pull-to-refresh, stale resume sync
- [x] Exercise detail with Hero image, steps, favourites and add-to-workout
- [x] Workouts tab, create/edit form, workout detail, done today, weekly counter
- [x] Animated rest timer, debounced search, favourites filter, adaptive two-pane library at 700 dp
- [x] Settings persistence, daily reminder, wger attribution
- [x] 79 unit, DAO, migration and widget tests; analyzer clean
- [x] Launcher icon and release signing configuration

## Screens

| Screen | Route / entry | What it does |
| --- | --- | --- |
| Exercise feed | `/exercises` | Hero card, lazy grid, search, muscle filter, favourites |
| Exercise detail | `/exercises/:id` | Hero image, description, steps, form cue, add to workout |
| Workouts | `/workouts` | Weekly momentum, week strip, filters, routine cards |
| Workout detail | `/workouts/:id` | Rest timer, set tracker, sets/reps, done today |
| Workout form | `/workouts/new`, `/workouts/:id/edit` | Create/edit, scheduled day or Any day (custom), exercise picker, validation |
| Settings | `/settings` | Theme, offline cache and sync, reminder, about, licences |

The library becomes two panes at 700 dp and wider; phones keep the pushed detail
route. The workout form and the exercise detail are full-screen routes; the rest
timer is a dismissible bottom sheet.

## Tech stack

| Concern | Package |
| --- | --- |
| State and DI | `flutter_riverpod` |
| Navigation | `go_router` |
| Networking | `dio`, `retrofit`, `json_serializable` |
| Database | `drift`, `drift_flutter` |
| Key-value storage | `shared_preferences` |
| Images | `cached_network_image` |
| Background work | `workmanager`, `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| Tests | `flutter_test`, `mocktail` |
| Lints | `flutter_lints` |

## Getting started

Requirements: Flutter 3.50+ (Dart 3.14+), Android SDK with the API 37
platform, and a device or emulator. The Android build uses Java 17 and core
library desugaring for the notification plugin.

```bash
flutter pub get
flutter run
```

No API key is needed: the wger API is public for reads. On first launch the
empty library offers a sync button; after that the feed works in airplane mode.

Checks before every commit:

```bash
flutter analyze
flutter test
```

### Recommended IDE

VS Code is the primary editor (fast, excellent Dart/Flutter extension). Keep
Android Studio installed for the emulator manager, Logcat and native Android
debugging. The project opens in either IDE with no extra setup.

## Architecture

```text
lib/
  main.dart          app entry point, SharedPreferences and reminder bootstrap
  app.dart           MaterialApp.router, themes, lifecycle observer
  core/              constants and shared extensions
  di/                Riverpod provider graph
  domain/            plain Dart models and Result<T>
  data/              remote API, drift database, mappers, repositories
  ui/                theme, router, widgets, feature screens/notifiers
  background/        Workmanager callback, scheduler, notifications
test/                helpers, wger fixtures, unit and widget tests
```

The UI renders state, Riverpod notifiers hold it, and repositories are the only
layer that talks to the API or database. See `lib/di/providers.dart` for the
dependency graph.

**Offline-first.** The exercise feed watches a drift stream, so it paints from
the cache immediately. A wger refresh upserts into drift and the stream emits;
the UI never waits on the network to show data. The same applies to workouts:
the tab, detail and weekly counter all derive from database streams.

**Schema.** v1 has `Exercises`, `Favourites`, `Workouts` and `WorkoutLines`.
v2 adds append-only `WorkoutLogs`; a log row is one completed session, which
gives `doneToday` and the weekly count from one query. Foreign keys cascade, and
the v1 → v2 migration only creates the new table, so existing routines survive.

**Lifecycle.** The app root observes `resumed` and refreshes the cache only when
the last successful sync is older than six hours. The last sync timestamp is
persisted through `SettingsRepository`.

**Reminders.** The settings screen saves the preference everywhere. Android
registers a daily Workmanager worker. iOS does not: Workmanager's
`BGAppRefreshTask` is opportunistic, and a manual device test showed it could
not deliver at the chosen time, so iOS schedules a repeating calendar
notification with `flutter_local_notifications`, `timezone` and
`flutter_timezone` instead. A denied notification permission keeps the switch
off and the stored value false. On desktop the preference is saved and the UI
says delivery is mobile-only. iOS delivery still respects the system's
notification and Focus settings, but it no longer depends on background
execution.

## API and attribution

CaliPlan reads exercises from the public
[wger API](https://wger.de/api/v2/) at `https://wger.de/api/v2/`.
The main endpoint is `exerciseinfo/` with `language=2` (English). Responses are
cached in drift so the exercise feed works in airplane mode. Exercise data and
images come from [wger.de](https://wger.de); the app names the source in Settings
and links to the open-source licence page.

## Design

Stone and terracotta, with a warm paper surface in light mode and near-black in
dark mode:

| Token | Value |
| --- | --- |
| Dark surface | `#1C1D1A` |
| Light surface | `#F5F0E6` |
| CTA / accent | `#A95038` |
| Success | `#A3C08F` dark · `#3F6B3A` light |
| Text and UI font | Plus Jakarta Sans |

Terracotta is reserved for primary actions and active states; badges, tags,
secondary icons and links use neutral stone greys. A soft green marks completed
sets, so "done" and "active" do not compete. Body text is at least 13 px, set
boxes and steppers are 44–48 dp, and the workout screen leads with the rest
timer and set tracker. The five visual exports were the reference for spacing,
cards, the week strip and the rest timer. Colours live only in
`lib/ui/theme/app_colors.dart` and `app_theme.dart`; a check rejects hardcoded
`Color(0x...)` values elsewhere.

The light theme uses the same terracotta and the same neutral roles, so switching
modes changes the surface tone rather than the product's identity.

## Core requirement coverage

| # | Requirement | Location | Status |
| --- | --- | --- | --- |
| 1 | 4+ screens incl. list, detail, form | `lib/ui/` | Done — six screens |
| 2 | Lazy list/grid from real data | `lib/ui/exercises/` | Done — `SliverGrid` over drift |
| 3 | Material 3 light/dark, theme colours | `lib/ui/theme/` | Done |
| 4 | Animation (Hero, controller) | `lib/ui/exercises/`, `lib/ui/widgets/` | Done — Hero, favourite scale, rest ring |
| 5 | Accessibility | all screens | Done — semantics, 1.5× text scale, 48 dp targets |
| 6 | Lifecycle and refresh on resume | `lib/app.dart` | Done — six-hour stale gate |
| 7 | State holders, no logic in UI | `lib/ui/*/` | Done — Riverpod notifiers |
| 8 | Bottom tabs + argument route | `lib/ui/router/app_router.dart` | Done — `/workouts/:id` |
| 9 | Loading/error/empty/data states | `lib/ui/widgets/` | Done on every data screen |
| 10 | Retrofit-style API + typed JSON | `lib/data/remote/` | Done — DTOs, client, mapper |
| 11 | Repository layer + injected DI | `lib/data/repositories/`, `lib/di/` | Done |
| 12 | Relational DB + saved setting | `lib/data/local/`, `shared_preferences` | Done — schema v2 |
| 13 | Background task + notification | `lib/background/` | Done — Workmanager on Android, calendar notification on iOS |

## Tests

```bash
flutter test
```

71 tests pass, covering:

- domain models, `Result` states and `ReminderSettings` defaults,
- wger JSON mapping against a real fixture,
- DAO CRUD, favourite cascade and workout completion logs,
- the v1 → v2 migration on a real database file,
- repository refresh, offline cache and failure translation,
- widget flows: feed, search debounce, detail, favourites, workouts, form,
  settings persistence, rest timer, adaptive layout and 1.5× text scale.

## Demo script (14 Dec)

1. **Cold start, offline.** Launch the app, show the cached feed. Enable airplane
   mode and reopen the library: the data is still there.
2. **Browse.** Type a query — the grid waits for the debounce and changes once.
   Pick a muscle filter, open an exercise: Hero image, steps and form cue.
3. **Favourite + add.** Tap the heart, tap the **Favourites** chip to show the
   saved collection, then "Add to workout" and choose a routine. The detail
   confirms the line was added.
4. **Build a routine.** Create "Push day", pick a weekday (or leave Any day
   for a custom routine), add two exercises, adjust sets and reps, save. The
   workouts tab updates from the stream.
5. **Train.** Open the routine. Tap a set to mark it done in green and start
   the rest timer; pause, add 15 s, resume. Mark "Done today" — the badge and
   weekly momentum increment.
6. **Personalise.** Switch to Dark, restart the app and show it persisted. Turn
   on the reminder, send a test notification, show the wger attribution.
7. **Wide layout.** Resize to tablet width: the library becomes two panes with
   the selected exercise on the right; narrow it again for the phone route.

## Release

Release signing uses a private keystore that is not in this repository.
`android/RELEASE.md` has the `keytool` command, the ignored `key.properties`
format and the build steps. The Gradle config falls back to debug keys when no
keystore is present, so `flutter run --release` still works for development.

```bash
flutter build apk --release
```

## Git conventions

Commit prefixes: `Feat:`, `Fix:`, `Test:`, `Docs:`, `Chore:`.

`main` is the stable line, `develop` integrates the daily branches, and each day
uses a `staging-feature-...` or `staging-fixing-...` branch. Never commit
`key.properties`, keystores or `.env` files.
