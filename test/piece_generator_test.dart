import 'dart:math';

import 'package:test/test.dart';
import 'package:words_of_light_game/game/board/board_logic.dart';
import 'package:words_of_light_game/game/pieces/piece_generator.dart';
import 'package:words_of_light_game/game/pieces/piece_model.dart';

Board _allFilled() => List<List<bool>>.generate(
      BoardLogic.size,
      (_) => List<bool>.filled(BoardLogic.size, true),
    );

void main() {
  group('PieceGenerator.pickOne', () {
    test('returns a piece from the catalog', () {
      final piece = PieceGenerator.pickOne(
        board: BoardLogic.emptyBoard(),
        rng: Random(42),
      );
      expect(
        PieceCatalog.all.map((p) => p.kind),
        contains(piece.kind),
      );
    });

    test('deterministic given the same seed', () {
      final p1 = PieceGenerator.pickOne(
        board: BoardLogic.emptyBoard(),
        rng: Random(123),
      );
      final p2 = PieceGenerator.pickOne(
        board: BoardLogic.emptyBoard(),
        rng: Random(123),
      );
      expect(p1.kind, p2.kind);
    });

    test('biases heavily toward fitting pieces when only single fits', () {
      // Fill everything except (0, 0) — only the single-cell piece fits.
      final board = _allFilled();
      board[0][0] = false;

      const trials = 500;
      var singleCount = 0;
      final rng = Random(1);
      for (var i = 0; i < trials; i++) {
        final piece = PieceGenerator.pickOne(board: board, rng: rng);
        if (piece.kind == PieceKind.single) singleCount++;
      }
      // With _fitBoost = 6.0, expected ~27% of picks should be single.
      // Use a conservative lower bound to avoid flake.
      expect(
        singleCount / trials,
        greaterThan(0.20),
        reason: 'fit-bias too weak: only $singleCount/$trials singles',
      );
    });

    test('pure: does not mutate the input board', () {
      final board = _allFilled();
      board[3][3] = false;
      final snap = [
        for (final row in board) [...row]
      ];
      PieceGenerator.pickOne(board: board, rng: Random(0));
      expect(board, snap);
    });
  });

  group('PieceGenerator.generateSet', () {
    test('returns exactly 3 pieces', () {
      final triple = PieceGenerator.generateSet(
        board: BoardLogic.emptyBoard(),
        rng: Random(0),
      );
      expect(triple.length, 3);
    });

    test('all 3 pieces come from the catalog', () {
      final triple = PieceGenerator.generateSet(
        board: BoardLogic.emptyBoard(),
        rng: Random(0),
      );
      final catalogKinds = PieceCatalog.all.map((p) => p.kind).toSet();
      for (final p in triple) {
        expect(catalogKinds, contains(p.kind));
      }
    });

    test('deterministic given the same seed', () {
      final t1 = PieceGenerator.generateSet(
        board: BoardLogic.emptyBoard(),
        rng: Random(7),
      );
      final t2 = PieceGenerator.generateSet(
        board: BoardLogic.emptyBoard(),
        rng: Random(7),
      );
      expect(
        t1.map((p) => p.kind).toList(),
        t2.map((p) => p.kind).toList(),
      );
    });

    test('on empty board, at least one piece fits', () {
      final triple = PieceGenerator.generateSet(
        board: BoardLogic.emptyBoard(),
        rng: Random(99),
      );
      final fits = triple.any(
        (p) => BoardLogic.canPlaceAnywhere(BoardLogic.emptyBoard(), p.shape),
      );
      expect(fits, isTrue);
    });

    test(
      'on board where only single-cell fits, every triple has a fitting piece',
      () {
        final board = _allFilled();
        board[3][3] = false;
        for (var seed = 0; seed < 50; seed++) {
          final triple = PieceGenerator.generateSet(
            board: board,
            rng: Random(seed),
          );
          final fits = triple.any(
            (p) => BoardLogic.canPlaceAnywhere(board, p.shape),
          );
          expect(
            fits,
            isTrue,
            reason: 'seed=$seed produced 3 unplaceable pieces',
          );
        }
      },
    );

    test(
      'on completely full board, returns 3 pieces and isGameOver remains true',
      () {
        final board = _allFilled();
        final triple = PieceGenerator.generateSet(
          board: board,
          rng: Random(0),
        );
        expect(triple.length, 3);
        expect(
          BoardLogic.isGameOver(board, triple.map((p) => p.shape).toList()),
          isTrue,
        );
      },
    );

    test('pure: does not mutate the input board', () {
      final board = _allFilled();
      board[5][5] = false;
      final snap = [
        for (final row in board) [...row]
      ];
      PieceGenerator.generateSet(board: board, rng: Random(0));
      expect(board, snap);
    });

    test('different seeds produce different sequences (sanity)', () {
      final triples = <List<PieceKind>>{};
      for (var seed = 0; seed < 20; seed++) {
        final t = PieceGenerator.generateSet(
          board: BoardLogic.emptyBoard(),
          rng: Random(seed),
        );
        triples.add(t.map((p) => p.kind).toList(growable: false));
      }
      // It's astronomically unlikely 20 different seeds all yield identical
      // triples. We just want >1 distinct outcome.
      expect(triples.length, greaterThan(1));
    });
  });
}
