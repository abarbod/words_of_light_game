# كلمات النور — Words of Light

A culturally-resonant Arabic skin on the Block Blast hyper-casual puzzle. Flutter + Flame, Android & iOS, RTL-native, Arabic-Indic numerals, Tajawal typography, and a Ramadan seasonal mode.

> **Status:** Single-developer build, MVP in progress. The pure game logic and the full UI shell are wired up; ads / IAP / Firebase are stubbed pending external setup. See [Roadmap](#roadmap).

See [`PRD.md`](PRD.md) for the product spec and [`CLAUDE.md`](CLAUDE.md) for the agent instructions and architectural rules.

---

## Stack

| Layer | Tech |
|---|---|
| App framework | Flutter 3 |
| Game engine | Flame 1.x |
| State | Riverpod 3.x with `@riverpod` codegen |
| Routing | go_router 17.x |
| Persistence | shared_preferences |
| Audio | audioplayers |
| UI animations | flutter_animate (widget layer only) |
| Fonts | google_fonts (Tajawal, runtime-loaded) |
| Lints | very_good_analysis 10.x |

Backend services (Firebase, AdMob, IAP) are intentionally **not** in `pubspec.yaml` yet — the service files are stubs that compile without those SDKs and are wired up once credentials exist (see [Service stubs](#service-stubs)).

---

## Quick start

### Prerequisites
- Flutter 3.41+ on stable channel (`brew install --cask flutter`)
- For iOS: Xcode 15+ from the App Store, then `sudo xcodebuild -runFirstLaunch` and `brew install cocoapods`
- For Android: Android Studio + Android SDK (or just SDK + cmdline-tools)

```bash
flutter pub get
dart run build_runner build              # one-time, generates *.g.dart
flutter run                              # picks first connected device
```

### Per-session loop (per `CLAUDE.md`)
```bash
dart format lib/ test/
flutter analyze                          # must be clean
flutter test                             # all must pass
```

### After editing any `@riverpod` or `@freezed` annotated file
```bash
dart run build_runner build
# or watch mode while iterating:
dart run build_runner watch
```

---

## Architecture

The game logic is **pure-Dart** — zero Flame, zero Flutter, zero `dart:async` — so it's directly unit-testable. Rendering is a pushed view of state, never the source of truth.

```
+-----------------------------------------------+
|  GameStateNotifier (Riverpod, in-memory)      |
|    GameState { board, tray, score, status }   |
|    placePiece / pause / resume / continueGame |
+----------------------+------------------------+
                       |  ref.watch
+----------------------v------------------------+
|  GameScreen (Flutter)                         |
|    GameWidget(BlockBlastGame) + Stack overlays|
|    pushes (board, tray) into the FlameGame    |
+----------------------+------------------------+
                       |  syncState
+----------------------v------------------------+
|  BlockBlastGame (Flame, view-only)            |
|    BoardComponent  +  PieceTrayComponent      |
|    drag → onTryPlace callback → notifier      |
+-----------------------------------------------+
```

**Pure-logic boundary** — these files have no UI imports and are 100%-tested:

| File | Role |
|---|---|
| [`lib/game/board/board_logic.dart`](lib/game/board/board_logic.dart) | `isValidPlacement`, `placePiece`, `clearLines`, `isGameOver`, `canPlaceAnywhere` |
| [`lib/game/pieces/piece_model.dart`](lib/game/pieces/piece_model.dart) | 32-piece catalog (single, dominoes, tetrominoes ×4 rotations, S/Z, I-pentomino, plus, 3×3 square) |
| [`lib/game/pieces/piece_generator.dart`](lib/game/pieces/piece_generator.dart) | Fit-biased weighted RNG; `generateSet` guarantees ≥1 placeable piece per tray (PRD §5.6) |
| [`lib/utils/arabic_numerals.dart`](lib/utils/arabic_numerals.dart) | Western → Arabic-Indic numeral conversion |

---

## Project layout

```
lib/
  main.dart                       # ProviderScope + MaterialApp.router + locale wiring
  game/
    block_blast_game.dart         # FlameGame root — thin, just mounts board + tray
    board/
      board_logic.dart            # PURE — unit-tested
      board_component.dart        # Flame: renders 8×8 grid, owns CellComponents
      cell_component.dart         # Flame: a single cell, push-only state
    pieces/
      piece_model.dart            # PURE — Piece + PieceCatalog
      piece_generator.dart        # PURE — weighted RNG with fit-bias
      piece_component.dart        # Flame: draggable piece
      piece_tray_component.dart   # Flame: 3-slot tray at bottom
    themes/
      theme_model.dart            # 6 themes (zellige free, qufi 500-pt, ottoman/desert/modern IAP, ramadan seasonal)
      theme_provider.dart         # Riverpod active-theme notifier
  providers/
    game_state.dart               # GameState + sealed GameStatus (Playing | Paused | GameOver)
    game_state_provider.dart      # Riverpod notifier — the game's brain
    settings_provider.dart        # Language, sound, music, theme — persisted
    high_score_provider.dart      # shared_preferences-backed
  screens/
    splash_screen.dart  home_screen.dart  game_screen.dart
    leaderboard_screen.dart  theme_store_screen.dart  settings_screen.dart
  widgets/
    score_display.dart            # Score + combo badge over Flame canvas
    game_over_overlay.dart        # Continue / New Game / Home
    pause_overlay.dart
  services/
    audio_service.dart            # Real audioplayers wrapper
    ad_service.dart               # Stub — see service stubs below
    iap_service.dart              # Stub
    leaderboard_service.dart      # Stub
    daily_challenge_service.dart  # Local-seeded fallback
  router/app_router.dart          # GoRouter, no magic strings (constants in app_constants)
  l10n/                           # ARB files (ar primary, en fallback)
  utils/
    app_colors.dart  app_constants.dart  arabic_numerals.dart  logger.dart

test/
  board_logic_test.dart           # 52 pure-logic tests
  piece_model_test.dart           # 13 catalog invariants
  piece_generator_test.dart       # 10 — determinism, fit-bias, "≥1 fits" guarantee
  game_state_test.dart            # GameStateNotifier behavior via ProviderContainer
  arabic_numerals_test.dart       # 6 — Arabic-Indic conversion
  widget/score_display_test.dart  # RTL + locale-driven numeral rendering
```

---

## Game mechanics

**Board:** 8×8, fixed. Cells are `bool` (filled / empty); theme art lives outside `board_logic.dart`.

**Pieces:** 3-slot tray. All 3 must be placed before a new tray spawns (PRD §5.2). No rotation — each rotational variant is a distinct piece.

**Scoring** (PRD §5.4):
| Action | Points |
|---|---|
| Cell placed | +1 |
| Row cleared | +80 |
| Column cleared | +80 |
| Combo (2 lines) | ×2 multiplier on clear points |
| Combo (3 lines) | ×3 |
| Combo (4+ lines) | ×4 |

**Continue:** one rewarded-ad continue per game; clears 5 random filled cells (PRD §5.5).

**Game over:** triggered when no piece in the current tray fits anywhere on the current board.

---

## Service stubs

These compile without their SDKs. Wire them when you have credentials:

| Service | What it does today | What to wire |
|---|---|---|
| [`ad_service.dart`](lib/services/ad_service.dart) | Tracks game-over count, respects `remove_ads` flag, logs "would show ad" | Add `google_mobile_ads`, set App ID in `Info.plist`/`AndroidManifest.xml`, replace the two `_show*` no-ops |
| [`iap_service.dart`](lib/services/iap_service.dart) | Marks "purchased" in shared_preferences | Add `in_app_purchase`, register product IDs in App Store Connect / Play Console, replace `_purchase` |
| [`leaderboard_service.dart`](lib/services/leaderboard_service.dart) | Returns empty list / no-op submit | `flutterfire configure`, add `firebase_core` + `cloud_firestore`, enable anonymous auth |
| [`daily_challenge_service.dart`](lib/services/daily_challenge_service.dart) | Local seed = Riyadh date (UTC+3) | Read `daily/{yyyy-MM-dd}` doc from Firestore once Firebase is wired |

The rest of the app calls these services unconditionally — there's no `if (firebaseEnabled)` boilerplate to strip out later.

---

## Localization

Arabic is the **primary** locale. English is a fallback.

- Numerals must go through `toArabicNumerals()` (`utils/arabic_numerals.dart`) — Tajawal does **not** auto-convert.
- Screens currently use `final isAr = Localizations.localeOf(context).languageCode == 'ar'` ternaries. The ARB files in [`lib/l10n/`](lib/l10n/) are present for migration to `gen-l10n` but not yet wired through every screen. **Do not** hardcode `Directionality(textDirection: ltr, ...)` anywhere — the app-level locale is the single source of truth (CLAUDE.md).
- Test in both directions after every UI change.

---

## Roadmap

MVP build order from CLAUDE.md (1–24):

| # | Step | Status |
|---|---|---|
| 1 | `board_logic.dart` + tests | done |
| 2 | `piece_model.dart` + `piece_generator.dart` | done |
| 3 | `BoardComponent` | done |
| 4 | `CellComponent` | done |
| 5 | `PieceTrayComponent` | done |
| 6 | `PieceComponent` (drag) | done |
| 7 | Placement validation + state update | done |
| 8 | Row/column clear detection (logic) | done |
| 8 | `ClearEffect` animation | not yet (polish pass) |
| 9 | `ComboEffect` float-up text | not yet (polish pass) |
| 10 | `ScoreDisplay` overlay | done |
| 11 | Game-over detection + overlay | done |
| 12 | HomeScreen + GoRouter navigation | done |
| 13 | Theme system (zellige + 5 placeholders) | done |
| 14 | Local high-score persistence | done |
| 15 | SettingsScreen | done |
| 16 | AdMob integration | stubbed |
| 17 | IAP integration | stubbed |
| 18 | Firebase anon auth + leaderboard | stubbed |
| 19 | Daily challenge | local seed, Firestore stub |
| 20 | Real theme art (PNGs) | not yet |
| 21 | Arabic localization (ARB wiring) | partial |
| 22 | Ramadan auto-activate (Hijri check) | not yet |
| 23 | Share score card | not yet |
| 24 | Production build + store submission | not yet |

---

## Verification

```bash
flutter analyze                  # zero errors, zero warnings
flutter test                     # 91 tests
```

The pure-logic suite ([`board_logic_test.dart`](test/board_logic_test.dart)) is the regression net — touch `board_logic.dart` and that file must stay 100% covered.

---

## Known gotchas

A subset of [`CLAUDE.md`](CLAUDE.md)'s gotcha list — the ones most likely to bite during the next sessions:

- **Riverpod 3 codegen names.** `class GameStateNotifier extends _$GameStateNotifier` generates `gameStateProvider` (the `Notifier` suffix is stripped). `class HighScore` → `highScoreProvider`.
- **`AsyncValue.value`, not `valueOrNull`.** Riverpod 3 renamed it.
- **Flame coordinate space.** `BoardComponent` is parented directly under the FlameGame, so `cellAtCanvasPoint` uses `position` directly. Don't nest the board under another transform without updating that math.
- **`build_runner` after annotation changes.** The `*.g.dart` files are committed-out via `analysis_options.yaml` excludes; if you change a `@riverpod` class, regenerate.
- **iOS audio session** (when wiring music): see CLAUDE.md gotcha #11 — needs `AVAudioSession` config in `AppDelegate.swift` for background-audio behavior.

---

## License

TBD.
