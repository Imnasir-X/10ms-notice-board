# Notice 101

A small, calm notice board on a single screen, built for the **10 Minute School – Junior Product Engineer (Flutter)** take-home.
Students see notices, unread ones stand out, and tapping a notice opens it in place and marks it read straight away. If the save fails, the change is rolled back and a snackbar offers Retry.

**Stack:** Flutter 3.50.3 (stable) · Dart 3.14 · flutter_riverpod 3 + riverpod_annotation/riverpod_generator · go_router · dio (mock interceptor) · freezed + json_serializable · easy_localization (English + বাংলা) · shared_preferences · connectivity_plus

- **APK:** [Releases](../../releases/latest). CI builds `notice-101.apk` when a `v*` tag is pushed, and every push to `main` also uploads it as an Actions artifact.
- **AI usage log:** [PROMPTS.md](PROMPTS.md), with every prompt in order and the AI mistakes I caught and fixed.

---

## Screenshots

These are rendered by `test/screenshots/screenshots_test.dart` on a 390×844 phone viewport with real fonts and the real mock data (see [Regenerating screenshots](#regenerating-screenshots)).

| Notices | Opened in place | Save failed (rollback) | Loading |
|---|---|---|---|
| ![](docs/screenshots/01_notices.png) | ![](docs/screenshots/02_notice_opened.png) | ![](docs/screenshots/03_save_failed_rollback.png) | ![](docs/screenshots/04_loading.png) |

| Empty | Error (offline) | Unread: all caught up | বাংলা |
|---|---|---|---|
| ![](docs/screenshots/05_empty.png) | ![](docs/screenshots/06_error_offline.png) | ![](docs/screenshots/07_unread_all_caught_up.png) | ![](docs/screenshots/08_bangla.png) |

| Dark | Settings + demo tools | Large text (1.6×) |
|---|---|---|
| ![](docs/screenshots/09_dark.png) | ![](docs/screenshots/10_settings.png) | ![](docs/screenshots/11_large_text.png) |

### On a real phone

> _To be added by the author: screenshots of every screen taken on one Android phone, plus a 30-second screen recording (open a notice → badge counts down → fail a save → rollback + Retry → Unread "all caught up" → airplane mode error → Retry after reconnecting)._

---

## How to run

```bash
flutter --version        # 3.50.x stable, Dart 3.14
flutter pub get
flutter run              # Android or iOS
```

The generated files (`*.g.dart`, `*.freezed.dart`) are committed, so the app runs without codegen. If you change a model or provider:

```bash
dart run build_runner build -d
```

Checks (the same ones CI runs):

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze          # No issues found
flutter test             # 56 tests pass; the screenshot renderer is skipped unless SCREENSHOTS=1
```

## How to see each state

Open **Settings** with the sliders icon at the top right. It has the language and theme toggles and two **demo tools**. Each demo switch fails one request and then turns itself off. Nothing else in the app ever fails at random.

| State | How to trigger it |
|---|---|
| **Loading (skeletons)** | Every load takes 5 s, so you see it on app start, after Retry, and after Settings → **Reload now**. |
| **Empty, "No notices yet"** | In `lib/features/notices/data/mock/mock_notice_api.dart`, comment out the line `'notices': selected,` (it is marked `EMPTY STATE`), then hot restart. |
| **Error + Retry** | Turn on airplane mode, then start the app (or use Settings → **Reload now**). The offline message appears. Turn airplane mode off and tap **Retry**. You can also use Settings → **Make the next load fail** → **Reload now** to see the server-error message. |
| **Optimistic open + badge countdown** | Tap any unread notice. It expands in place, the **New** label and dot disappear, and the badge counts down immediately, before the 0.5 s save returns. |
| **Save failed (rollback)** | Settings → **Make the next save fail**, then open an unread notice. It goes back to unread and the snackbar says "Couldn't mark as read" with **RETRY**. The same works for **Mark all read**, which rolls back only the notices it changed. Saves made while offline roll back the same way. |
| **Unread filter, "You're all caught up"** | Tap **Unread**, then **Mark all read**. |
| **Read state survives a restart** | Open a notice, kill the app and open it again. The notice is still read. |
| **Pull to refresh** | Pull the list down. If the refresh fails, the list stays and a snackbar offers Retry. |
| **Language / theme / large text** | Use the toggles in Settings, or your phone's font size setting. At large sizes "Mark all read" becomes an icon button with the same label. |

## Architecture

```
lib/
├─ main.dart                       composition root: binds the repository to the mock, disables Riverpod retry
├─ app/                            MaterialApp.router, go_router (single "/" route)
├─ core/
│  ├─ theme/                       palette → ColorScheme, AppSpacing + NoticeColors ThemeExtensions, light/dark
│  ├─ settings/                    theme mode (persisted)
│  ├─ debug/demo_failures.dart     the "fail next load / save once" switch
│  ├─ network/                     ConnectivityChecker (connectivity_plus)
│  ├─ storage/  time/              SharedPreferences provider, injectable clock
└─ features/notices/
   ├─ domain/                      Notice, NoticeFeed (freezed), NoticeCategory, NoticeFailure,
   │                               NoticeRepository contract + its provider (overridden in main)
   ├─ data/                        DTOs (exact wire shapes), mapper, MockNoticeApi (Dio interceptor),
   │                               ReadFlagsStore (shared_preferences), NoticeRepositoryImpl, DI module
   └─ presentation/                NoticesController (optimistic saves, rollback, refresh merge),
                                   filter + expanded-notice state, relative time, screen + widgets
```

Requests flow like this: **screen → `NoticesController` → `NoticeRepository` (domain contract) → `NoticeRepositoryImpl` → Dio → `MockNoticeApi` interceptor.**
The presentation layer never imports `data/`. `test/architecture_test.dart` enforces this on every run.

### Mock API

`MockNoticeApi` is a Dio `Interceptor` that answers requests itself instead of letting them reach the network (a "mock adapter"). It reads the brief's local JSON from `assets/mock/notices.json` and keeps the read flags in memory, so the next GET after a successful save returns the new state.

| Call | Returns |
|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | `200`, same shape, only `is_read: false` |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` (404 for an unknown id) |
| `POST /notices/read-all` | `200 { updated: <count> }` |

Before each answer it asks `connectivity_plus` whether the device is online. Offline becomes a Dio connection error, which the repository maps to `NoticeOfflineFailure`. The UI only ever sees `NoticeFailure`s and shows friendly text, never a raw error.

## Key decisions

- **Optimistic updates live in one place.** `NoticesController` flips `isRead` at once, records the id in `pendingIds`, and on failure rolls back exactly the ids that save touched. A rollback from Mark all read never touches notices that were already read, or that another save is handling.
- **Double taps.** The controller ignores a save for a notice that is already read or pending, and ignores a second Mark all read while one is running. On top of that, a second tap on the same card within 400 ms is ignored, so a double tap cannot open and then immediately close a notice.
- **Refresh vs. pending saves.** After a refresh answers, its data is merged with the state *at that moment*: notices still pending keep their optimistic value. A generation counter drops any older response that lands after a newer one.
- **Read state on the device.** The mock server forgets everything on restart, like a fresh backend would. The repository saves confirmed reads to shared_preferences and merges them into every fetch. Failed saves are never stored.
- **Unread filter.** The app loads the full list once (it needs every notice for the badge) and filters on the device, so switching chips doesn't cost another 5 s of skeletons. `GET /notices?filter=unread` is implemented and tested in the mock and the repository. The open notice stays visible under Unread after it becomes read, so it doesn't disappear while the student is reading it.
- **Dependency inversion with Riverpod.** `noticeRepositoryProvider` is declared in `domain/` and throws until it is overridden. `main.dart` binds it to the mock implementation, and tests bind a hand-driven fake. That is how screens stay free of `data/` imports.
- **No automatic retries.** `ProviderScope(retry: (_, _) => null)`: a failed load stays failed until the student taps Retry, exactly as the brief describes. A test checks it.
- **Accessibility.** Unread is shown four ways besides colour: a bold title, a dot, the **New** label, and full opacity (read cards fade back). Each card is one screen-reader node, read as "Unread notice. Title. 2 h ago · Exams", with expanded state and an open/close hint. The badge announces "6 unread notices", and the skeleton announces "Loading notices". Layouts have no fixed heights, and a widget test runs Bangla at 2× text. The skeleton's pulse stops when the system asks to remove animations.
- **Bangla.** All UI text is in `assets/translations/{en,bn}.json` (none is hard-coded). Notices carry both languages. Numbers and weekdays are localized ("২৯ মিনিট আগে", "বুধ"), and one font, Hind Siliguri (OFL, weights 400/500/700 only), is bundled for both scripts so Bangla and English share one look on every phone.
- **material_ui.** Flutter 3.47+ moved Material to `package:material_ui`, and the old `flutter/material.dart` import is deprecated. The app imports `material_ui` and registers `GlobalMaterialLocalizations.delegates` from it, because easy_localization's delegate list only covers the legacy types.

### Two things in the brief that contradict each other

1. **Delay: 5 s or 0.5 s?** The States and Must-have sections say the mock answers after **5 seconds** "so the skeleton stays visible". The Mock API section says "about **half a second**". I used **5 s for loads** (GET), so the skeleton can be checked as asked, and **0.5 s for saves** (POST), so the optimistic update and rollback feel like a real network. Both are constructor parameters of `MockNoticeApi` (`loadDelay`, `saveDelay`).
2. **`published_at` is only a time of day** (`"09:45:00"`) in the brief's sample, but the UI needs "2 h ago / Yesterday / Mon". The 5 original notices are kept **exactly as given**, and the 7 I added use full ISO-8601 dates (`2026-12-10T18:20:00+06:00`). `parsePublishedAt` accepts both. A time-only value is read as *today* on the server clock (`server_time`), or *yesterday* if that would be in the future. Unit tests cover both forms and a month boundary.

## What I cut

- **Swipe to mark read/unread with undo** (bonus). Left out on purpose: tap-to-open already marks read, and a swipe that marks *unread* adds a second, conflicting optimistic path for little student value.
- **Attachment chip** (bonus). The sample data has no links, and doing it properly needs `url_launcher` and platform setup.
- Real backend, pagination, push notifications, and deep links to a single notice. go_router is in place, so `/notices/:id` would be a small addition.
- Pixel-diff (golden) checks in CI. Screenshots are rendered locally only, because font rasterisation differs between machines.

## With more time

- Retry failed saves automatically when connectivity comes back, using a small outbox, while keeping the manual Retry.
- `integration_test` on a real device/emulator in CI, plus golden tests pinned to one CI image.
- A "Reset demo data" tool, and moving the demo tools behind a debug-only flag for production builds.
- Server-side unread filtering with caching per filter, once the list is paginated.
- Attachment chips and swipe actions with proper undo, after checking with design.
- Release signing and a Play Store internal-testing track.

## Tests

`flutter test` runs 56 tests:

- **Controller** (`notices_controller_test.dart`): optimistic read and badge, rollback of only the failed notice, double tap sends one save, Retry after failure, Mark all read optimistic + rollback + double tap, refresh keeps pending saves, stale responses dropped, Retry from error, no automatic retry.
- **Screen** (`notices_screen_test.dart`): skeleton → list, tap expands and badge counts down before the save returns, failed save → snackbar → RETRY, double tap, Mark all read + rollback, error → Retry, empty, Unread → all caught up, category chips, pull to refresh during a pending save, Bangla at 2× text, semantics.
- **End to end through the real data layer** (`app_flow_test.dart`): 12 notices / 6 unread, demo save failure + Retry, offline error + Retry after reconnecting, demo load failure, **restart persistence**, language and theme switches.
- **Data**: the mock API's exact shapes, unread filter, read/read-all memory, 404, offline, one-shot failures; repository ordering, restart persistence, failed saves not stored; `published_at` parsing.
- **Architecture**: presentation and domain never import data.

### Regenerating screenshots

```bash
SCREENSHOTS=1 TZ=Asia/Dhaka FLUTTER_ROOT="$(dirname "$(dirname "$(which flutter)")")" \
  flutter test test/screenshots --update-goldens
```

## CI

`.github/workflows/ci.yml` does the following:

- Checks that generated code is up to date, then runs format, analyze and tests.
- Builds a release APK, signed with the debug key because it is a demo build.
- Uploads the APK as an artifact on every push to `main`, and attaches it to the GitHub Release for `v*` tags.

## AI usage

The app was built with an AI coding agent working from the brief and my written instructions. Every prompt, in order, and the AI mistakes caught and fixed along the way are in **[PROMPTS.md](PROMPTS.md)**.

All data is fictional.
