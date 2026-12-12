# Notice 101

A calm, single-screen notice board for the **10 Minute School – Junior Product Engineer (Flutter)** take-home. Unread notices stand out, tapping one opens it in place and marks it read at once, and a failed save rolls back with a Retry snackbar.

- **APK:** [download the latest release](https://github.com/Imnasir-X/10ms-notice-board/releases/latest) (`notice-101.apk`)
- **AI usage log:** [PROMPTS.md](PROMPTS.md)

## Screenshots

Rendered by `test/screenshots/screenshots_test.dart` on a 390×844 viewport with the real fonts and mock data.

| Notices (light) | Notices (dark) | Opened in place | Save failed (rollback) |
|---|---|---|---|
| ![](docs/screenshots/01_notices_light.png) | ![](docs/screenshots/02_notices_dark.png) | ![](docs/screenshots/03_notice_opened.png) | ![](docs/screenshots/04_save_failed_rollback.png) |

| Loading | Loading (dark) | Empty | Error (offline) |
|---|---|---|---|
| ![](docs/screenshots/05_loading.png) | ![](docs/screenshots/06_loading_dark.png) | ![](docs/screenshots/07_empty.png) | ![](docs/screenshots/08_error_offline.png) |

| Unread: all caught up | Settings with demo tools | বাংলা | বাংলা, opened (dark) |
|---|---|---|---|
| ![](docs/screenshots/09_all_caught_up.png) | ![](docs/screenshots/10_settings_demo_tools.png) | ![](docs/screenshots/11_bangla.png) | ![](docs/screenshots/12_bangla_opened_dark.png) |

| Large text (1.6×) | Filters: Show + Category |
|---|---|
| ![](docs/screenshots/13_large_text.png) | ![](docs/screenshots/14_filter_groups.png) |

## On a real phone

Recorded on one Android phone with the release APK (v1.2.0).

**30-second screen recording:** [docs/phone/notice101_demo_30s.mp4](docs/phone/notice101_demo_30s.mp4) (captioned: loading, unread badges, tap to read, category filters, reload skeleton, English, light and dark themes)

| বাংলা, unread | বাংলা, opened | Exams filter | Settings (বাংলা) | Loading skeleton |
|---|---|---|---|---|
| ![](docs/phone/01_bangla_unread.png) | ![](docs/phone/02_bangla_opened.png) | ![](docs/phone/03_exams_filter.png) | ![](docs/phone/04_settings_bangla.png) | ![](docs/phone/05_loading_skeleton.png) |

| Settings (English, light) | Classes filter | English, dark | All caught up (বাংলা) | Unread + Exams, caught up |
|---|---|---|---|---|
| ![](docs/phone/06_settings_english_light.png) | ![](docs/phone/07_english_filter.png) | ![](docs/phone/08_english_dark.png) | ![](docs/phone/09_all_caught_up_bangla.png) | ![](docs/phone/10_unread_caught_up_english.png) |

## Run it

```bash
flutter --version        # 3.50.x stable, Dart 3.14
flutter pub get
flutter run              # debug build: Settings includes the demo tools
```

The app opens in Bangla; English is in Settings (gear icon). Generated files (`*.g.dart`, `*.freezed.dart`) are committed; after changing a model or provider run `dart run build_runner build -d`.

Same checks as CI:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze          # No issues found
flutter test             # 74 tests; the screenshot renderer is skipped unless SCREENSHOTS=1
```

## How to see each state

The release APK has Demo tools on so reviewers can trigger the save rollback and other states from Settings. CI builds it with `--dart-define=DEMO_TOOLS=true`. The demo tools (fail the next load or save once, then switch off) also appear in any debug build (`flutter run`). A plain `flutter build apk --release` hides them. Nothing in the app fails at random.

| State | How to trigger it |
|---|---|
| **Loading (skeletons)** | Every load takes 5 s: on app start, after Try again, or Settings → **Reload now**. |
| **Empty** | In `lib/features/notices/data/mock/mock_notice_api.dart`, comment out the line marked `EMPTY STATE` (`'notices': selected,`), then hot restart. |
| **Error + Retry** | Settings → **Make the next load fail** → **Reload now** shows the server-error version. Or turn on airplane mode and start the app (or **Reload now**), then turn it off and tap **Try again**. |
| **Save failed (rollback)** | Settings → **Make the next save fail**, then open an unread notice. It goes back to unread and the snackbar offers **Retry**. Mark all read rolls back the same way. Saves made offline also roll back, in any build. |
| **Badge countdown** | Tap an unread notice: it expands, loses **New** and its dot, and the badge drops before the 0.5 s save returns. |
| **All caught up** | Tap **Unread**, then **Mark all read**. **Show all notices** switches back to All. |
| **Read state survives a restart** | Open a notice, kill the app, open it again. |

## Stack and structure

Flutter 3.50.3 · Dart 3.14 · flutter_riverpod 3 + riverpod_generator · go_router · dio (mock interceptor) · freezed + json_serializable · easy_localization (বাংলা + English) · shared_preferences · connectivity_plus. One font, Hind Siliguri (OFL, Regular 400 and Bold 700), for both scripts. Medium (500) is left out because it draws the Bangla digit ১ as a broken stroke.

`features/notices/{domain,data,presentation}`; the screen never imports `data/` (checked by `test/architecture_test.dart`). Requests go **screen → NoticesController → NoticeRepository → NoticeRepositoryImpl → Dio → MockNoticeApi**, an interceptor that answers the four calls from `assets/mock/notices.json` and keeps read flags in memory. Before answering it checks connectivity, so offline becomes a `NoticeOfflineFailure`; the UI only ever shows friendly text, never a raw error.

| Call | Returns |
|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` |
| `GET /notices?filter=unread` | `200`, same shape, only `is_read: false` |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` (404 for an unknown id) |
| `POST /notices/read-all` | `200 { updated: <count> }` |

## Key decisions

- **Optimistic saves in one place.** `NoticesController` flips `isRead` at once, tracks in-flight ids in `pendingIds` (which also blocks double taps), and on failure rolls back only those ids.
- **Refresh never undoes a pending save**, and a generation counter drops a slower, older response.
- **Read state on the device.** Confirmed reads go to shared_preferences and are merged into every fetch; failed saves are never stored.
- **Unread filter on the device**, so switching chips doesn't cost another 5 s load. `GET /notices?filter=unread` is still implemented and tested.
- **Dependency inversion.** `noticeRepositoryProvider` lives in `domain/` and throws until `main.dart` binds it to the mock; tests bind a fake.
- **No automatic retries** (`ProviderScope(retry: …)` returns null): a failed load waits for the student's Try again.
- **Two filter groups, two looks.** *Show* (All / Unread) uses solid chips and one is always on; *Category* uses outlined chips with the category icon and can be cleared. A divider sits between them, and screen readers hear each group's name, so "All" and "Exams" both being on reads as two choices, not a bug.
- **Bangla in the তুমি voice.** UI text and the 7 added notices speak to the student informally (জমা দাও, দেখে নিও). The 5 brief notices are kept byte-for-byte, so two of them stay formal (থাকুন, করুন).
- **Accessibility.** Unread is shown by bold title, dot and **New** label, not colour alone; read titles and the grey meta line ("Yesterday · General") keep ≥ 4.5:1 contrast in light and dark (tested). Cards are single screen-reader nodes, and layouts survive 2× text.

### Two things in the brief that contradict each other

1. **Delay: 5 s or 0.5 s?** The States and Must-have sections say the mock answers after **5 seconds** "so the skeleton stays visible". The Mock API section says "about **half a second**". I used **5 s for loads** (GET), so the skeleton can be checked as asked, and **0.5 s for saves** (POST), so the optimistic update and rollback feel like a real network. Both are constructor parameters of `MockNoticeApi` (`loadDelay`, `saveDelay`).
2. **`published_at` is only a time of day** (`"09:45:00"`) in the brief's sample, but the UI needs "2 h ago / Yesterday / Mon". The 5 original notices are kept **exactly as given**, and the 7 I added use full ISO-8601 dates (`2026-12-10T18:20:00+06:00`). `parsePublishedAt` accepts both. A time-only value is read as *today* on the server clock (`server_time`), or *yesterday* if that would be in the future. Unit tests cover both forms and a month boundary.

## What I cut

- **Swipe to mark read/unread** (bonus): a second, conflicting optimistic path for little student value.
- **Attachment chip** (bonus): the sample data has no links.
- Real backend, pagination, push, deep links, and golden checks in CI (font rendering differs between machines).

## With more time

- An outbox that retries failed saves when the connection returns.
- `integration_test` on an emulator in CI, plus pinned golden tests.
- Release signing and a Play Store internal track.

## Tests

`flutter test` covers the controller (optimistic read, rollback, double tap, Mark all read, refresh vs. pending save, stale responses), the screen (states, filters, chips on one line, no skeleton layout jump, Bangla at 2× text, semantics), the real data layer end to end (restart persistence, offline, demo failures), theme contrast, and the layer rules. Regenerate screenshots with:

```bash
SCREENSHOTS=1 TZ=Asia/Dhaka FLUTTER_ROOT="$(dirname "$(dirname "$(which flutter)")")" \
  flutter test test/screenshots --update-goldens
```

CI (`.github/workflows/ci.yml`) checks generated code, format, analyze and tests, then builds a release APK (debug-signed demo build, Demo tools on) and attaches it to the GitHub Release on `v*` tags.

All data is fictional.
