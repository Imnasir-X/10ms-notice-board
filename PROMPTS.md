# AI usage log

This app was built with an AI coding agent. Below are the prompts, in order: first what I gave it, then the working steps it followed, one per commit. The last section lists the AI mistakes that were really found during the build and how each was fixed. Nothing in it is invented. Every item can be traced to a commit or to a test that failed first.

---

## 1. The brief

> The full "Notice 101" assessment brief PDF (goal, wireframes for Notices / Notice opened / Save failed, Loading / Empty / Error states, UI/UX rules, must-haves, bonus, data, stack and rules, deliverables, mock API table, mock data).

## 2. My additions to the brief (agreed plan)

> Features: "No notices yet" empty view (comment out mock response); offline error via connectivity_plus gating the mock, Retry after reconnect; category chips must-have (Exams, Classes, ...); faded read cards; language + theme toggles; semantics labels, large font support. REMOVE swipe-with-undo.
>
> Data/API: mock GET /notices, GET /notices?filter=unread, POST /notices/{id}/read, POST /notices/read-all with exact shapes; keep their 5 notices + add 7 with full dates; relative times ("2 h ago", "Yesterday", "Mon"); 5 s delay loads, 0.5 s saves; read flags in shared_preferences.
>
> Code: screens never import data layer; disable Riverpod auto retry; failed save rolls back only affected notices; refresh must not overwrite pending save; tests for rollback, Retry, double taps, Mark all read, restart.
>
> Repo: PROMPTS.md linked from README with real AI-mistake notes; README note on delay conflict (5 s vs 0.5 s) and date handling; screenshots of all screens/states + APK link (GitHub release); GitHub Actions analyze + test; 10+ real commits.
>
> Order: core first, toggles + APK last.

## 3. Build instruction given to the agent

> Build the Flutter take-home "Notice 101" and push it as a new public repo `10ms-notice-board`. Read the brief PDF (look at the wireframe pages as images and match the layout), the brief notes and the agreed plan; the plan overrides the brief where they differ. Copy the Bangla strings exactly from the PDF.
>
> Make 10+ real, incremental, meaningful commits as you build (scaffold, theme + l10n, domain models, mock API, repository, providers, list UI, expand/read + rollback, filters/badge, states, persistence, tests, CI, README). Never fake or empty commits.
>
> Stack: latest stable Flutter / Dart 3; flutter_riverpod + riverpod_annotation codegen (riverpod_generator, build_runner), go_router, dio with a mock adapter, freezed + json_serializable, easy_localization (en + bn, no hard-coded user text), shared_preferences for read flags, connectivity_plus. Folders features/notices/{data,domain,presentation}; presentation never imports data. Theme-driven colours/spacing, light + dark, palette #0891B2 #E6F6FA #0F2530 #E5484D. Disable Riverpod automatic retry.
>
> Features: single-screen notice list; All/Unread filter chips + category chips (Classes, Exams, General) + unread count badge; pull to refresh; skeleton loading (5 s delay on GET), saves 0.5 s; empty view "No notices yet" (comment out the mock response to trigger) and Unread empty "You're all caught up"; error view with Retry, offline detected via connectivity_plus gating the mock, Retry works after reconnect; unread obvious without colour alone (bold + dot + "New" label), read cards faded; tap expands in place and marks read optimistically, badge counts down instantly; Mark all read optimistic; failed save rolls back only affected notices, snackbar with Retry, no raw error; double-tap protection; refresh must not overwrite pending saves; read state survives restart; debug switch to make next load or save fail once; language + theme toggles; Semantics labels and large-font support. No swipe-with-undo. Attachment chip only if trivial.
>
> Data/API: the four calls with the brief's exact response shapes; read flags kept in memory in the mock and persisted; keep their 5 notices + add 7 fictional ones (12 total, en/bn) with full ISO dates; relative times localized.
>
> Quality: `dart format` clean, `flutter analyze` zero issues, unit + widget tests for rollback, Retry, double taps, Mark all read, restart persistence, all passing. GitHub Actions running analyze + test, and building a release APK attached to a GitHub Release on tag.
>
> Repo docs: README (how to run, how to trigger each state, architecture, key decisions, what was cut, more-time plan, the 5 s vs 0.5 s conflict, time-only published_at handling, screenshots); PROMPTS.md with the prompts one by one and only real AI mistakes. Render real screenshots of every state if possible, otherwise leave a placeholder for phone screenshots and a 30-second recording.
>
> Never pay anything, never add real API keys. If something loops more than twice, stop and report.

## 4. Working steps (the agent's own task list, one per commit)

1. Scaffold the app with `flutter create` (android, ios), then add the dependencies (riverpod 3, riverpod_generator 4, freezed 4, json_serializable, go_router, dio, easy_localization, shared_preferences, connectivity_plus).
2. Map the palette to light and dark `ColorScheme`s, and put spacing and notice colours in `ThemeExtension`s. Set up easy_localization en/bn, go_router with one route, a persisted theme mode, and `ProviderScope(retry: null)`.
3. Domain: freezed `Notice`/`NoticeFeed`, `NoticeCategory`, a sealed `NoticeFailure`, and the `NoticeRepository` contract with a provider that `main` overrides.
4. Data models: DTOs with the exact wire shapes (snake_case via build.yaml); the mock JSON with the brief's 5 notices verbatim plus 7 new ones with ISO dates; a `parsePublishedAt` that handles time-only values; `ReadFlagsStore`.
5. Mock API as a Dio interceptor: the four calls, in-memory read flags, 5 s / 0.5 s delays, a connectivity check, a one-shot failure switch, and the commented "EMPTY STATE" line.
6. `NoticeRepositoryImpl`: map DTOs, sort newest first, merge the read ids saved on the device, and turn every error into a `NoticeFailure`. Wire it in `main`.
7. `NoticesController`: optimistic `markRead`/`markAllRead` with rollback of only the affected ids, `pendingIds` as a double-tap guard, `refresh()` that keeps pending values, a generation counter, and `reload()` for Retry. Write unit tests with a hand-driven fake.
8. UI: cards (bold + dot + New, read fade, expand in place), chips, badge, skeleton, empty / caught-up / error views, snackbars with Retry, pull to refresh, Semantics.
9. Widget tests for every behaviour in step 8, including Bangla at 2× text.
10. Settings sheet: language, theme, "fail next load / save once", Reload now.
11. Data-layer, end-to-end and architecture tests (restart persistence through the real data layer).
12. GitHub Actions: check that generated code is up to date, then format, analyze and test; release APK as an artifact and attached to v* releases.
13. Render screenshots of every state with real fonts, look at each one, and fix what they show.
14. README and this file.

---

## 5. AI mistakes found and fixed during the build

Each of these was caught by the analyzer, a failing test, or by looking at the rendered screenshots. None of them reached a commit unfixed.

1. **Bangla text was about to be copied wrong.** Extracting the brief's JSON from the PDF with `pdftotext` added stray spaces after the ু vowel sign (`ছু টির`, `থাকু ন`, `নতু ন`). The strings were checked against the rendered page and compared character by character with a script. The committed `notices.json` has the correct `ছুটির`, `থাকুন`, `নতুন`.
2. **Deprecated Material bridge.** The first app wiring wrapped the app in `MaterialUiCompatibilityBridge`. The analyzer flagged it as deprecated (Material now lives in `package:material_ui`), so it was removed.
3. **Bangla had no Material/Cupertino localizations.** Only easy_localization's delegates were registered, and those are the legacy `flutter/material` types. The Bangla widget test printed "A CupertinoLocalizations delegate that supports the bn locale was not found". Fixed by registering `GlobalMaterialLocalizations.delegates` from material_ui.
4. **"Mark all read" overflowed the app bar** in Bangla at 2× text (caught by the large-font widget test). At large text sizes it is now an icon button with the same tooltip and label.
5. **"You're all caught up" would have crashed.** The message view used a `LayoutBuilder` inside `SliverFillRemaining(hasScrollBody: false)`, which throws "LayoutBuilder does not support returning intrinsic dimensions". The widget test for the Unread filter caught it. Inside slivers the view is now non-scrolling.
6. **A test that could not fail.** The first version of "an older refresh cannot overwrite a newer reload" awaited a future that never completed, using a timeout that returned `true`, so it passed vacuously. It was rewritten to release the stale request with *different* data and assert that it is ignored.
7. **Retry test assumed timing.** It expected to see skeletons after Retry, but the fake repository answered instantly. The fetch is now gated so the skeleton is actually checked.
8. **Translations hung after the first widget test.** easy_localization loads JSON through `rootBundle`, whose cached futures belong to the first test's fake-async zone. From the second test on, nothing rendered. Tests now load translations from disk with a small `AssetLoader`.
9. **Over-strict semantics assertion.** `matchesSemantics` failed on the focus flag that `InkWell` adds, and `containsSemantics` is deprecated. The test now uses `isSemantics` with explicit expanded state.
10. **Custom text styles lost the font.** The `AppBar` title, chip labels and snackbar used bare `TextStyle`s, which have no font family. This showed up in the rendered screenshots as placeholder boxes. They now derive from the theme's `textTheme`.
11. **Screenshots leaked state between shots.** shared_preferences was reset only once per file, so notices read in one screenshot were still read in the next. The "Save failed" shot therefore showed no rollback, because the notice was already read and the controller correctly ignored the save. Each shot now starts from a fresh install.
12. **A lazy-list assertion.** The restart test counted unread cards, but `ListView` only builds visible items, so it found 4 instead of 5. It now asserts on the unread badge.
13. **Awaiting itself in `build()`.** A draft of `NoticesController.build()` returned `future` from inside `build` when a newer load had started. That can wait on itself. It was removed before the commit, and the generation counter is now only checked in `refresh()` and `reload()`.
14. **Double override in the test helper.** The end-to-end tests overrode `noticeRepositoryProvider` while the helper also did ("Tried to override a provider twice"). The helper's repository is now optional.
15. **Analyzer `prefer_initializing_formals`.** The mock API and repository constructors were rewritten with Dart 3.14 private named parameters (`required this._dio`).
