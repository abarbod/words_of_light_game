---
name: flutter-dart-patterns
description: >
  Production-ready Dart and Flutter patterns: null safety, sealed state,
  async composition, widget architecture, Riverpod 2, GoRouter, Flame integration,
  RTL/Arabic support. Activate when writing or reviewing any Flutter/Dart code.
---

# Flutter/Dart Patterns — Block Blast Arabic

## Null Safety
```dart
// Prefer patterns over ! operator
final name = user?.name ?? 'Unknown';
final display = switch (user) {
  User(:final name) => name,
  null => 'Unknown',
};
// Guard early return — never force-unwrap
String getUserName(User? user) {
  if (user == null) return 'Unknown';
  return user.name;
}
```

## Sealed State (No Boolean Flags)
```dart
sealed class GameStatus {}
final class GamePlaying extends GameStatus {}
final class GameOver   extends GameStatus { final int score; const GameOver(this.score); }
final class GamePaused extends GameStatus {}

// Exhaustive switch — compiler enforces all branches
Widget build(GameStatus s) => switch (s) {
  GamePlaying() => const GameCanvas(),
  GameOver(:final score) => GameOverOverlay(score: score),
  GamePaused() => const PauseOverlay(),
};
```

## Async + BuildContext Safety
```dart
Future<void> _handleContinue() async {
  await adService.showRewarded();
  if (!mounted) return;         // always guard after await
  ref.read(gameProvider.notifier).continueGame();
}
```

## Widget Extraction (Classes Not Methods)
```dart
// BAD: private method prevents const/optimization
Widget _buildScore() => Text('$score');

// GOOD: separate class, const-compatible
class _ScoreText extends StatelessWidget {
  const _ScoreText(this.score);
  final int score;
  @override Widget build(BuildContext context) => Text('$score');
}
```

## Riverpod Notifier Pattern
```dart
@riverpod
class GameStateNotifier extends _$GameStateNotifier {
  @override GameState build() => const GameState.initial();

  void addScore(int points) =>
      state = state.copyWith(score: state.score + points);
}
```

## Immutable Board State (Pure Functions)
```dart
// Board is List<List<bool>> — always return new instance, never mutate
Board placePiece(Board board, PieceShape shape, int row, int col) {
  final next = [for (final r in board) [...r]];
  for (final (dr, dc) in shape) next[row + dr][col + dc] = true;
  return next;
}
```

## Flame + Riverpod Bridge
```dart
// Flame components cannot use ref directly
// Solution: pass callback from Flutter GameScreen into FlameGame
class BlockBlastGame extends FlameGame {
  final void Function(int score) onScoreUpdate;
  BlockBlastGame({required this.onScoreUpdate});
}

// In GameScreen widget:
GameWidget(game: BlockBlastGame(
  onScoreUpdate: (s) => ref.read(gameStateProvider.notifier).setScore(s),
))
```

## RTL Arabic Numerals
```dart
String toArabicNumerals(int n) {
  const w = '0123456789';
  const a = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) {
    final i = w.indexOf(c); return i >= 0 ? a[i] : c;
  }).join();
}
// Use: Text(toArabicNumerals(score)) when locale == Arabic
```

## Error Handling
```dart
void main() {
  FlutterError.onError = (d) {
    FlutterError.presentError(d);
    FirebaseCrashlytics.instance.recordFlutterFatalError(d);
  };
  PlatformDispatcher.instance.onError = (e, s) {
    FirebaseCrashlytics.instance.recordError(e, s, fatal: true);
    return true;
  };
  runApp(const ProviderScope(child: App()));
}
```
