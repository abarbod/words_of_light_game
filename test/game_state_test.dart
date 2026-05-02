import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words_of_light_game/game/board/board_logic.dart';
import 'package:words_of_light_game/providers/game_state.dart';
import 'package:words_of_light_game/providers/game_state_provider.dart';

ProviderContainer _container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('GameStateNotifier.build (initial state)', () {
    test('starts in GamePlaying with empty board and 3 pieces', () {
      final c = _container();
      final state = c.read(gameStateProvider);
      expect(state.status, isA<GamePlaying>());
      expect(state.score, 0);
      expect(state.linesClearedTotal, 0);
      expect(state.piecesPlacedTotal, 0);
      expect(state.continuesUsed, 0);
      expect(state.tray.length, 3);
      expect(state.tray.whereType<Object>().length, 3);
      // Every cell of the initial board is empty.
      for (var r = 0; r < BoardLogic.size; r++) {
        for (var c2 = 0; c2 < BoardLogic.size; c2++) {
          expect(state.board[r][c2], isFalse);
        }
      }
    });

    test('newGame(seed) is deterministic — same seed yields same first tray',
        () {
      final c1 = _container()..read(gameStateProvider.notifier).newGame(seed: 7);
      final c2 = _container()..read(gameStateProvider.notifier).newGame(seed: 7);
      final t1 = c1.read(gameStateProvider).tray.map((p) => p?.kind).toList();
      final t2 = c2.read(gameStateProvider).tray.map((p) => p?.kind).toList();
      expect(t1, t2);
    });
  });

  group('GameStateNotifier.placePiece', () {
    test('places a piece, marks it null in tray, and increments score', () {
      final c = _container()..read(gameStateProvider.notifier).newGame(seed: 0);
      final n = c.read(gameStateProvider.notifier);
      final piece = c.read(gameStateProvider).tray[0]!;

      final placed = n.placePiece(0, 0, 0);
      expect(placed, isTrue);
      final state = c.read(gameStateProvider);
      // Piece slot now empty (or replenished if all 3 had been used).
      // We placed only one, so slot 0 is null.
      expect(state.tray[0], isNull);
      // Score increased by at least cell count.
      expect(state.score, greaterThanOrEqualTo(piece.cellCount));
      expect(state.piecesPlacedTotal, 1);
    });

    test('returns false for out-of-bounds placement', () {
      final c = _container()..read(gameStateProvider.notifier).newGame(seed: 0);
      final n = c.read(gameStateProvider.notifier);
      // Anchor 8,8 is out of bounds for any non-empty piece.
      expect(n.placePiece(0, 8, 8), isFalse);
      expect(c.read(gameStateProvider).piecesPlacedTotal, 0);
    });

    test('returns false when called on an already-used (null) tray slot', () {
      final c = _container()..read(gameStateProvider.notifier).newGame(seed: 0);
      final n = c.read(gameStateProvider.notifier);
      n.placePiece(0, 0, 0);
      // Slot 0 is now null (assuming there were 3 pieces — we placed 1).
      // If not null (because all 3 were placed and replenished), this test
      // is vacuous. Guard: check for null first.
      if (c.read(gameStateProvider).tray[0] == null) {
        expect(n.placePiece(0, 7, 7), isFalse);
      }
    });
  });

  group('GameStateNotifier pause / resume', () {
    test('pause toggles status to GamePaused', () {
      final c = _container();
      final n = c.read(gameStateProvider.notifier);
      n.pause();
      expect(c.read(gameStateProvider).status, isA<GamePaused>());
    });

    test('resume from paused returns to GamePlaying', () {
      final c = _container();
      final n = c.read(gameStateProvider.notifier);
      n.pause();
      n.resume();
      expect(c.read(gameStateProvider).status, isA<GamePlaying>());
    });

    test('pause is a no-op when already paused', () {
      final c = _container();
      final n = c.read(gameStateProvider.notifier);
      n.pause();
      n.pause();
      expect(c.read(gameStateProvider).status, isA<GamePaused>());
    });
  });
}
