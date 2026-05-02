# CLAUDE.md — كلمات النور (Block Blast Arabic) v2
# Agent Instructions for Claude Code

Read this file completely at the start of every session.
Then read PRD.md. Then read existing code before writing new code.

---

## Project Identity

Flutter + Flame hyper-casual puzzle game. Arabic/Islamic skin on Block Blast mechanics.
Android + iOS. Single developer. Claude Code is the primary coding agent.
Stack: Flutter 3, Flame 1, Riverpod 2, Firebase, AdMob, IAP.

---

## Session Start Protocol (Required Every Session)

```
1. Read CLAUDE.md (this file)
2. Read PRD.md
3. Run: flutter analyze  → note any existing issues
4. Read relevant source files before modifying them
5. Implement changes
6. Run: dart format lib/ test/
7. Run: flutter analyze  → must be clean (zero warnings)
8. Run: flutter test     → all tests must pass
9. Update CLAUDE.md if new gotcha discovered this session
```

Never skip steps 6–8. A session is not done until analyze + tests pass.

---

## Project Structure

```
lib/
  main.dart                        # Entry, ProviderScope, Firebase init, GoRouter
  game/
    block_blast_game.dart          # FlameGame subclass — root game component, thin
    board/
      board_logic.dart             # PURE DART — zero Flame dependency, unit tested
      board_component.dart         # Flame Component — renders 8×8 grid
      cell_component.dart          # Flame Component — single cell render
    pieces/
      piece_model.dart             # Data: shape offsets, theme color
      piece_generator.dart         # PURE DART — weighted random generation
      piece_tray_component.dart    # Flame Component — bottom tray, 3 pieces
      piece_component.dart         # Flame Component — draggable piece
    effects/
      clear_effect.dart            # Flame Effect — row/col clear animation
      combo_effect.dart            # Flame Effect — multiplier float-up text
      place_effect.dart            # Flame Effect — cell fill pop
    themes/
      theme_model.dart             # Data: colors, tile image paths, sound paths
      theme_provider.dart          # Riverpod provider — active theme
  screens/
    splash_screen.dart
    home_screen.dart
    game_screen.dart               # Flutter Widget wrapping GameWidget
    leaderboard_screen.dart
    theme_store_screen.dart
    settings_screen.dart
  widgets/
    score_display.dart             # Flutter overlay — score shown above game
    game_over_overlay.dart         # Flutter overlay — post-game actions
    pause_overlay.dart             # Flutter overlay — pause menu
    combo_badge.dart               # Reusable combo display widget
  services/
    ad_service.dart                # AdMob: load, show, frequency gate
    iap_service.dart               # IAP: purchase, restore, entitlement check
    leaderboard_service.dart       # Firestore: read/write scores
    daily_challenge_service.dart   # Firestore: fetch daily seed
    audio_service.dart             # audioplayers: SFX + music management
  providers/
    game_state_provider.dart       # Score, combo, game over flag, continue used
    settings_provider.dart         # Language, sound, music, active theme
    leaderboard_provider.dart      # Async leaderboard fetch
  models/
    score_entry.dart               # Firestore leaderboard document model
  router/
    app_router.dart                # GoRouter config — all routes + deep links
  l10n/
    app_ar.arb                     # Arabic strings (PRIMARY)
    app_en.arb                     # English strings (fallback)
  utils/
    arabic_numerals.dart           # int → Arabic-Indic numeral string
    app_colors.dart                # All color constants (no hardcoding elsewhere)
    app_constants.dart             # Board size, scoring values, timing constants
    logger.dart                    # dart:developer log() wrapper — never use print()

test/
  board_logic_test.dart            # Unit tests — pure board functions
  piece_generator_test.dart        # Unit tests — piece generation
  game_state_test.dart             # Unit tests — Riverpod provider logic
  widget/
    home_screen_test.dart
    game_over_overlay_test.dart

assets/
  images/
    tiles/
      zellige/cell_filled.png      # 64×64 dp @3x, PNG
      qufi/cell_filled.png
      ottoman/cell_filled.png
      ramadan/cell_filled.png
      desert/cell_filled.png
      modern/cell_filled.png
    ui/
      logo.png
      icon_512.png
  audio/
    sfx/
      place.mp3                    # < 100KB
      clear.mp3                    # < 100KB
      combo.mp3                    # < 100KB
      gameover.mp3                 # < 100KB
    music/
      ambient_zellige.mp3          # < 2MB, loops
      ambient_ramadan.mp3          # < 2MB, loops
```

---

## Dart / Flutter Rules — Never Violate

### Type Safety
```dart
// NEVER — crashes at runtime
final name = user!.name;
dynamic value = something;

// ALWAYS — null-safe patterns
final name = user?.name ?? 'Unknown';
final display = switch (user) {
  User(:final name) => name,
  null => 'Unknown',
};
```

### No `print()` — Ever
```dart
// NEVER
print('debug message');

// ALWAYS
import 'dart:developer';
log('debug message', name: 'BoardLogic');
```

### Widget Purity
- `build()` methods: zero business logic, zero async calls, zero subscriptions
- No `setState` — Riverpod exclusively for all state
- Extract widgets to separate classes, not private `_build*()` methods
- `const` constructors everywhere possible — prevents unnecessary rebuilds

```dart
// BAD — private method, prevents framework optimization
Widget _buildHeader() => Container(...);

// GOOD — separate class, const-compatible, reusable
class _PageHeader extends StatelessWidget {
  const _PageHeader(this.title);
  final String title;
  @override Widget build(BuildContext context) => Container(...);
}
```

### Immutable State
```dart
// NEVER — boolean flag soup allows impossible states
class GameState {
  bool isLoading = false;
  bool isGameOver = false;
  bool hasError = false;
}

// ALWAYS — sealed types, impossible states unrepresentable
sealed class GameStatus {}
final class GamePlaying extends GameStatus {}
final class GameOver extends GameStatus { final int score; const GameOver(this.score); }
final class GamePaused extends GameStatus {}
```

### Context After Await
```dart
// ALWAYS check mounted after any await in StatefulWidget
Future<void> _handleContinue() async {
  await adService.showRewarded();
  if (!mounted) return;  // ← required guard
  ref.read(gameStateProvider.notifier).continueGame();
}
```

### No Unused `async`
```dart
// BAD — async overhead with no await
Future<void> doSomething() async {
  return someSync();
}

// GOOD
void doSomething() => someSync();
// or if return type required:
Future<void> doSomething() => Future.value(someSync());
```

### Final Over Var
```dart
// ALWAYS prefer final for locals, const for compile-time constants
final items = <String>[];        // mutable list, immutable reference
const boardSize = 8;             // compile-time constant
```

---

## Riverpod Rules

Use `@riverpod` annotation codegen exclusively. No `StateProvider`, no `ChangeNotifierProvider`.

```dart
// Correct async provider pattern
@riverpod
Future<List<ScoreEntry>> leaderboard(Ref ref) async {
  return ref.watch(leaderboardServiceProvider).getTopScores();
}

// Correct notifier pattern
@riverpod
class GameStateNotifier extends _$GameStateNotifier {
  @override
  GameState build() => const GameState.initial();

  void placePiece(PieceModel piece, int row, int col) {
    // Pure state update — no side effects here
    state = state.copyWith(
      board: BoardLogic.placePiece(state.board, piece.shape, row, col),
      score: state.score + piece.shape.length,
    );
    _checkClears();
  }
}
```

**Riverpod + Flame bridge:** Flame components cannot use `ref` directly.
Use one of these patterns:
1. Flutter `GameWidget` overlays for score/UI (preferred for UI)
2. Pass a callback from `GameScreen` widget into `FlameGame` constructor
3. Use a global `ProviderContainer` accessed via a service locator (last resort)

Never try to use `ConsumerWidget` inside a Flame `Component`.

---

## Flame Game Engine Rules

### FlameGame stays thin
```dart
class BlockBlastGame extends FlameGame {
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(BoardComponent());
    add(PieceTrayComponent());
    // Thin: just mounts child components
  }
}
```

### Board Logic is Pure Dart — No Flame Dependency
```dart
// lib/game/board/board_logic.dart
// Zero imports from flame. All functions pure — input → output.
// Every function here must have a unit test.

typedef Board = List<List<bool>>;
typedef PieceShape = List<(int row, int col)>;

abstract final class BoardLogic {
  static const int size = 8;

  static bool isValidPlacement(
    Board board,
    PieceShape shape,
    int anchorRow,
    int anchorCol,
  ) {
    return shape.every((offset) {
      final r = anchorRow + offset.$1;
      final c = anchorCol + offset.$2;
      return r >= 0 && r < size && c >= 0 && c < size && !board[r][c];
    });
  }

  /// Returns new Board — never mutates input
  static Board placePiece(
    Board board,
    PieceShape shape,
    int anchorRow,
    int anchorCol,
  ) {
    assert(isValidPlacement(board, shape, anchorRow, anchorCol));
    final next = [for (final row in board) [...row]];
    for (final (dr, dc) in shape) {
      next[anchorRow + dr][anchorCol + dc] = true;
    }
    return next;
  }

  /// Returns (newBoard, rowsCleared, colsCleared)
  static (Board, int, int) clearLines(Board board) { ... }

  /// Game over when zero pieces from the set can be placed anywhere
  static bool isGameOver(Board board, List<PieceShape> pieces) { ... }
}
```

### Component Communication
- Components communicate via Flame events (`add(BoardClearEvent(...))`)
- No direct references between sibling components
- Parent components coordinate children — not the other way

### Preload Assets
```dart
@override
Future<void> onLoad() async {
  // Load all theme images in onLoad() — never in render()
  await images.loadAll([
    'tiles/zellige/cell_filled.png',
    'tiles/qufi/cell_filled.png',
    // ...
  ]);
}
```

---

## RTL / Arabic Rules — Never Compromise

```dart
// NEVER hardcode LTR anywhere
Directionality(textDirection: TextDirection.ltr, child: ...)  // ← FORBIDDEN

// ALWAYS rely on app-level locale
// Set in MaterialApp:
MaterialApp.router(
  locale: ref.watch(settingsProvider).locale,
  supportedLocales: const [Locale('ar'), Locale('en')],
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  ...
)
```

```dart
// Arabic-Indic numerals — ALWAYS convert for display
// lib/utils/arabic_numerals.dart
String toArabicNumerals(int n) {
  const western = '0123456789';
  const arabic  = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) {
    final i = western.indexOf(c);
    return i >= 0 ? arabic[i] : c;
  }).join();
}

// Usage:
Text(toArabicNumerals(score))  // shows ١٢٣٤ not 1234 in Arabic mode
```

**After every UI change:** test both RTL (Arabic) and LTR (English) modes.
Use Flutter DevTools → Widget Inspector → toggle locale to verify.

---

## Firebase Rules

```dart
// Anonymous auth — enable in Firebase Console before first write
// Every Firestore write requires auth:
Future<void> ensureSignedIn() async {
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }
}

// Firestore security rules (set in Firebase Console):
// match /scores/{doc} { allow read; allow write: if request.auth != null; }
// match /daily/{doc} { allow read; allow write: if false; }  // server-only
```

**Offline resilience:** game must work 100% offline.
Never block game start on Firebase. Wrap all Firestore calls in try/catch.
Local score is source of truth — Firestore is bonus sync only.

---

## AdMob Rules

```dart
// Test unit IDs — use during ALL development
const interstitialTestId = 'ca-app-pub-3940256099942544/1033173712';
const rewardedTestId      = 'ca-app-pub-3940256099942544/5224354917';
// Switch to real IDs ONLY in final production build

// Frequency gate — track in SharedPreferences
Future<void> maybeShowInterstitial() async {
  final prefs = await SharedPreferences.getInstance();

  // Never show if user purchased remove_ads
  final adsRemoved = prefs.getBool('remove_ads') ?? false;
  if (adsRemoved) return;

  final count = prefs.getInt('game_over_count') ?? 0;
  await prefs.setInt('game_over_count', count + 1);
  if (count % 2 != 0) return;  // show every 2nd game over

  await _interstitial?.show();
  _loadNextInterstitial();       // preload immediately after show
}
```

Always call `_loadAd()` at app start. Always reload after each ad show.
Keep ads preloaded — don't make user wait after game over.

---

## IAP Rules

```dart
// Check entitlement before every ad show — not just at purchase time
Future<bool> hasRemovedAds() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('remove_ads') ?? false;
}

// Persist purchase immediately on complete
void _handlePurchase(PurchaseDetails purchase) async {
  if (purchase.productID == 'remove_ads' &&
      purchase.status == PurchaseStatus.purchased) {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remove_ads', true);
    // TODO: server-side receipt verification for production
  }
}

// REQUIRED by Apple — always implement restorePurchases
Future<void> restorePurchases() =>
    InAppPurchase.instance.restorePurchases();
```

IAP gates cosmetics and ad removal ONLY. Never gate gameplay.

---

## GoRouter Navigation

```dart
// lib/router/app_router.dart
@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/home',   builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/game',   builder: (_, __) => const GameScreen()),
      GoRoute(path: '/leaderboard', builder: (_, __) => const LeaderboardScreen()),
      GoRoute(path: '/themes', builder: (_, __) => const ThemeStoreScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
}
```

Route constants defined as `const String` in `app_constants.dart`.
No magic route strings anywhere in the codebase.

---

## analysis_options.yaml (Required)

```yaml
include: package:very_good_analysis/analysis_options.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    missing_required_param: error
    missing_return: error

linter:
  rules:
    avoid_print: true
    prefer_const_constructors: true
    prefer_final_locals: true
    unawaited_futures: true
    always_declare_return_types: true
    avoid_catches_without_on_clauses: true
    always_use_package_imports: true
```

Zero analyzer warnings in committed code.
`// ignore:` suppressions require a comment explaining why.

---

## Testing Standards

### Board Logic — 100% Coverage Required
```dart
// test/board_logic_test.dart
group('BoardLogic.isValidPlacement', () {
  test('returns true for empty board + any valid shape', () { ... });
  test('returns false when piece would go out of bounds', () { ... });
  test('returns false when piece overlaps filled cell', () { ... });
});

group('BoardLogic.clearLines', () {
  test('clears full row', () { ... });
  test('clears full column', () { ... });
  test('clears multiple rows simultaneously', () { ... });
  test('returns correct cleared counts', () { ... });
  test('does not clear incomplete rows', () { ... });
});

group('BoardLogic.isGameOver', () {
  test('returns false when placements exist', () { ... });
  test('returns true when no piece can be placed', () { ... });
});
```

### Riverpod Providers — Use ProviderContainer
```dart
test('GameStateNotifier.placePiece updates score', () {
  final container = ProviderContainer();
  addTearDown(container.dispose);

  container.read(gameStateProvider.notifier).placePiece(...);
  expect(container.read(gameStateProvider).score, greaterThan(0));
});
```

### Widget Tests — RTL Required
```dart
testWidgets('ScoreDisplay shows Arabic numerals in ar locale', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('ar'),
        home: const ScoreDisplay(),
      ),
    ),
  );
  expect(find.text('١٢٣'), findsOneWidget);
});
```

Target coverage: 100% on `board_logic.dart`, 80%+ on providers, widget tests for all overlays.

---

## Build & Deploy Commands

```bash
# Dev run (Android)
flutter run --flavor dev -t lib/main_dev.dart

# Run all tests
flutter test --coverage

# Format
dart format lib/ test/

# Analyze
flutter analyze

# Build release APK (Play Store)
flutter build apk --release --flavor prod -t lib/main_prod.dart

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release --flavor prod

# Build iOS release
flutter build ios --release --flavor prod

# Check outdated packages
flutter pub outdated

# Generate Riverpod + Freezed code
dart run build_runner build --delete-conflicting-outputs
```

---

## Known Gotchas — Read Before Each Session

1. **Flame + Riverpod bridge:** Flame `Component` classes cannot use `ref`. Use Flutter
   `GameWidget` overlays (preferred) or pass callbacks into FlameGame constructor.
   Never try to inject a `ProviderContainer` into a Flame component directly.

2. **RTL drag coordinates:** Flutter drag gesture recognizers work in LTR coordinate
   space even when locale is RTL. Test piece drag on physical device or with
   `debugDefaultTargetPlatformOverride` in RTL mode. Piece tray layout may need
   explicit `TextDirection.rtl` wrapping for correct visual order.

3. **Tajawal + Arabic-Indic numerals:** Tajawal font does NOT auto-convert Western
   digits to Arabic-Indic. Always pass numbers through `toArabicNumerals()` before
   displaying in Arabic mode.

4. **AdMob test IDs:** NEVER use real ad unit IDs during development — you risk
   Google policy violation. The test IDs always return test ads. Switch to real IDs
   only in the final production build before Play Store upload.

5. **firebase_auth anonymous:** Must be enabled in Firebase Console → Authentication →
   Sign-in Providers → Anonymous → Enable. Without this, all Firestore writes fail
   silently if security rules require `request.auth != null`.

6. **flutter_animate + Flame:** Two completely separate rendering pipelines.
   `flutter_animate` only works on Flutter `Widget`s. Flame animations use Flame's
   own `Effect` system on `Component`s. Mixing them causes visual glitches.

7. **Flame GameWidget sizing:** Use `CameraComponent` with explicit bounds matching
   8×8 board aspect ratio. Don't rely on `MediaQuery` inside Flame components —
   Flame has its own coordinate space.

8. **iOS App Store primary locale:** Set to `ar-SA` in App Store Connect settings,
   not just in the app. Without this, Arabic ASO keywords don't index correctly.

9. **build_runner conflicts:** Always run `dart run build_runner build --delete-conflicting-outputs`
   after adding/modifying `@riverpod` or `@freezed` annotated classes. Stale
   generated files cause cryptic compile errors.

10. **mounted check:** After every `await` in a `StatefulWidget` method, check
    `if (!mounted) return;` before accessing `context`. Flutter 3.7+ lint will
    warn on `context.mounted` — use that instead of `mounted` when available.

11. **Audio on iOS:** `audioplayers` requires `AVAudioSession` configuration for
    background audio. Add to `AppDelegate.swift`:
    ```swift
    try? AVAudioSession.sharedInstance().setCategory(.ambient)
    ```
    Otherwise music stops when screen locks or another app plays audio.

12. **Piece drag on Flame:** Use `DragCallbacks` mixin on the piece component.
    `onDragUpdate` fires in Flame's coordinate space — convert to board grid index
    using the board component's position and cell size. Account for piece anchor offset
    so the piece centers under the finger, not top-left corner.

---

## MVP Build Order — Follow Exactly

Do not skip ahead. Each step depends on the previous.

```
 1. [ ] board_logic.dart — pure functions, 100% unit tested
 2. [ ] piece_model.dart + piece_generator.dart — pure, unit tested
 3. [ ] BoardComponent — renders 8×8 grid (static, no interaction)
 4. [ ] CellComponent — renders single cell with theme art
 5. [ ] PieceTrayComponent — shows 3 static pieces at bottom
 6. [ ] PieceComponent — drag from tray to board (ghost preview)
 7. [ ] Piece placement validation + board state update
 8. [ ] Row/column clear detection + ClearEffect animation
 9. [ ] ComboEffect — multiplier float-up text
10. [ ] ScoreDisplay overlay (Flutter widget over Flame canvas)
11. [ ] GameOver detection + GameOverOverlay widget
12. [ ] HomeScreen + navigation (GoRouter)
13. [ ] Theme system — zellige default only, ThemeModel + ThemeProvider
14. [ ] Local high score persistence (shared_preferences)
15. [ ] Settings screen (language, sound, theme)
16. [ ] AdMob integration (interstitial + rewarded) with test IDs
17. [ ] IAP integration (remove_ads + 3 theme packs)
18. [ ] Firebase anonymous auth + Firestore leaderboard
19. [ ] Daily challenge (Firestore seeded board)
20. [ ] Remaining themes (qufi, ottoman, desert, modern, ramadan)
21. [ ] Arabic localization complete (.arb files, RTL verification)
22. [ ] Ramadan mode (auto-activate, seasonal skin, iftar countdown)
23. [ ] Share score card
24. [ ] Production build + store submission

← START HERE: Step 1
```

---

## Definition of Done Per Feature

A feature is only done when ALL of the following are true:

- [ ] Logic has unit tests in `test/` directory
- [ ] `flutter analyze` shows zero warnings
- [ ] `dart format` applied to all modified files
- [ ] Works correctly in Arabic RTL mode
- [ ] Works correctly in English LTR mode
- [ ] Arabic-Indic numerals display correctly when locale = Arabic
- [ ] Tested on Android emulator (API 30+)
- [ ] No hardcoded strings — all in `.arb` files
- [ ] No `print()` statements — `log()` from `dart:developer` only
- [ ] No `dynamic` types introduced

---

## Do Not Build (v1)

Real-time multiplayer, cloud save, iPad layout, push notifications,
level editor, social login, in-game chat, web version, blockchain.
