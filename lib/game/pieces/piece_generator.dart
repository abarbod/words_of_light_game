import 'dart:math';

import 'package:words_of_light_game/game/board/board_logic.dart';
import 'package:words_of_light_game/game/pieces/piece_model.dart';

abstract final class PieceGenerator {
  /// Multiplier on weights for pieces that fit the current board (PRD §5.6).
  static const double _fitBoost = 6.0;

  /// Generate the next tray of 3 pieces, biased toward shapes that fit
  /// the current board. Guarantees at least one of the 3 is placeable
  /// somewhere on `board` — unless no catalog piece fits at all (caller's
  /// `BoardLogic.isGameOver` will then return true).
  static List<Piece> generateSet({
    required Board board,
    required Random rng,
  }) {
    final triple = <Piece>[
      pickOne(board: board, rng: rng),
      pickOne(board: board, rng: rng),
      pickOne(board: board, rng: rng),
    ];

    bool fits(Piece p) => BoardLogic.canPlaceAnywhere(board, p.shape);

    if (triple.any(fits)) return triple;

    final fittingPieces = PieceCatalog.all.where(fits).toList();
    if (fittingPieces.isEmpty) {
      return triple;
    }
    triple[2] = fittingPieces[rng.nextInt(fittingPieces.length)];
    return triple;
  }

  /// Pick a single piece from the catalog using fit-biased weighted random.
  /// Deterministic given a seeded `rng`.
  static Piece pickOne({required Board board, required Random rng}) {
    final catalog = PieceCatalog.all;
    final weights = <double>[];
    var total = 0.0;
    for (final p in catalog) {
      final base = _baseWeight(p.kind);
      final w =
          BoardLogic.canPlaceAnywhere(board, p.shape) ? base * _fitBoost : base;
      weights.add(w);
      total += w;
    }

    final pick = rng.nextDouble() * total;
    var acc = 0.0;
    for (var i = 0; i < catalog.length; i++) {
      acc += weights[i];
      if (pick < acc) return catalog[i];
    }
    return catalog.last;
  }

  static double _baseWeight(PieceKind kind) {
    return switch (kind) {
      PieceKind.single => 4.0,
      PieceKind.domino2H || PieceKind.domino2V => 3.0,
      PieceKind.i3H || PieceKind.i3V => 2.5,
      PieceKind.corner3N ||
      PieceKind.corner3E ||
      PieceKind.corner3S ||
      PieceKind.corner3W =>
        2.5,
      PieceKind.i4H || PieceKind.i4V => 2.0,
      PieceKind.l4N || PieceKind.l4E || PieceKind.l4S || PieceKind.l4W => 2.0,
      PieceKind.j4N || PieceKind.j4E || PieceKind.j4S || PieceKind.j4W => 2.0,
      PieceKind.t4N || PieceKind.t4E || PieceKind.t4S || PieceKind.t4W => 2.0,
      PieceKind.s4H || PieceKind.s4V => 2.0,
      PieceKind.z4H || PieceKind.z4V => 2.0,
      PieceKind.square2 => 3.0,
      PieceKind.i5H || PieceKind.i5V => 1.5,
      PieceKind.plus5 => 1.5,
      PieceKind.square3 => 1.0,
    };
  }
}
