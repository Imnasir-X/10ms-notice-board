# AI usage log

An AI coding agent wrote the code for this app from the prompts below. I gave it the brief and these messages, reviewed what it produced, and sent review points back.

Below, in order: my own messages, the brief, the plan and build instruction, the agent's working steps, my polish request after v1.0.0, and the AI mistakes caught along the way.

---

## 0. My own messages to the agent (verbatim, typos included)

> And listen i wanna apply on 10 MS junior product engineer

> First tell me whats u gonna build

> You built it and add yo the git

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

## 5. Polish request after reviewing v1.0.0

The review points I sent after v1.0.0 (the brief's palette and stack stayed mandatory). Points 13–15 are shortened here:

> 1. Filter chip row horizontally scrollable so nothing wraps (English "General" was wrapping). Filled chips: tinted when unselected, solid when selected, no outlines.
> 2. Snackbar: remove the thick black outline artifact; add bottom padding to the list so the snackbar/last card don't overlap.
> 3. Skeleton: match the real layout (header badge, chip row, card shapes), slightly darker so it's visible in light and dark mode; no layout jump on data arrival.
> 4. Read cards: fade less; read title must have ≥4.5:1 contrast against its card in light AND dark; icon tile stays visible. Unread must remain obvious without colour alone (bold + dot + "New" label).
> 5. Settings icon → gear. Hide "Demo tools" unless kDebugMode (or a compile-time flag); keep a documented way to trigger failure states in debug. Update README's "how to trigger states" accordingly.
> 6. Error state icon red (#E5484D) on its pink circle.
> 7. Soft card style: page background #F6F7F9 in light, radius 16, no border, very light shadow. In dark mode use a lighter surface tone instead of shadow so cards still separate.
> 8. Category differentiation using ONLY tints/shades of the brief palette (cyan/navy/#E6F6FA etc.) plus a distinct icon per category — no new hues like amber/violet.
> 9. One font family for both scripts: Hind Siliguri, bundle only weights 400, 500, 700 (OFL licence file kept, from Google Fonts' official repo), update pubspec, remove Noto Sans Bengali, fix README font line. Bold Bangla headings, slightly bigger titles.
> 10. Warmer, friendly copy (en + bn) and a small illustration on the empty and all-caught-up states, drawn with Flutter shapes/CustomPainter or an SVG you author — no stock art, no new package unless truly needed. Add a short action line like "Check back after class".
> 11. Default language Bangla (English via toggle). Natural Bangla relative times ("২ ঘণ্টা আগে").
> 12. Mock data: the 5 original notices from the brief stay VERBATIM. Rewrite only the 7 added ones to sound like real 10 Minute School notices (mock exam, assignment deadline, live class reschedule, bonus content, etc.). If titles or read flags change, update tests asserting counts (12 notices, 6 unread) accordingly.
> 13. README: cut by about a third. Put screenshots, APK link and run steps on top. Keep the "5 s vs 0.5 s" and published_at sections intact. Cut Architecture and Key decisions hardest. Keep the placeholder for phone screenshots/30 s recording but word it as a short "Phone recording: coming" line.
> 14. PROMPTS.md: trim the AI-mistakes list to the 5–6 most important, clearly explainable ones. Do NOT invent any prompts. Note honestly that an AI agent built the code from these.
> 15. Repo description and topics.

The agent made each point its own commit (or a few small ones), re-rendered every screenshot and looked at them before release v1.1.0.

## 6. AI mistakes caught and fixed

The six that mattered most. Each was caught by a failing test, the analyzer, or by looking at a rendered screenshot.

1. **Bangla text was about to be copied wrong.** Extracting the brief's JSON with `pdftotext` added stray spaces after the ু vowel sign (`ছু টির`, `থাকু ন`). The strings were compared character by character with the rendered PDF, so `notices.json` has the correct `ছুটির`, `থাকুন`, `নতুন`.
2. **Bangla had no Material/Cupertino localizations.** Only easy_localization's delegates were registered, which cover the legacy `flutter/material` types; the Bangla widget test failed with "A CupertinoLocalizations delegate that supports the bn locale was not found". Fixed by registering `GlobalMaterialLocalizations.delegates` from material_ui.
3. **"You're all caught up" would have crashed.** The message view used a `LayoutBuilder` inside `SliverFillRemaining(hasScrollBody: false)`, which throws because LayoutBuilder can't report intrinsic sizes. The Unread-filter widget test caught it; inside slivers the view is now non-scrolling.
4. **A test that could not fail.** The first "an older refresh cannot overwrite a newer reload" test awaited a future that never completed, behind a timeout that returned `true`, so it passed without checking anything. It now releases the stale response with different data and asserts it is ignored.
5. **Screenshots leaked state between shots.** shared_preferences was reset once per file, so the "Save failed" shot used a notice that an earlier shot had already read, and no rollback appeared. Each shot now starts from a fresh install.
6. **The "black outline" round the snackbar was a test artefact.** Flutter tests draw shadows as hard black outlines unless `debugDisableShadows` is turned off, so the first screenshots showed a thick black border that a phone would not. The renderer now draws real shadows, and the snackbar elevation was lowered as well.
