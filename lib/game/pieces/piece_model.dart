import 'package:words_of_light_game/game/board/board_logic.dart';

/// Identifier for each distinct piece available to the generator.
/// Each kind maps 1:1 to a fixed shape — no rotation in v1 (PRD §5.2),
/// so each rotational variant is its own kind.
///
/// Naming convention for rotated pieces:
///   N = upright / original
///   E = rotated 90° clockwise
///   S = rotated 180°
///   W = rotated 270° clockwise
/// `H` / `V` is used for pieces with only horizontal/vertical orientations
/// (lines, dominoes, S, Z).
enum PieceKind {
  single,

  domino2H,
  domino2V,

  i3H,
  i3V,

  corner3N,
  corner3E,
  corner3S,
  corner3W,

  i4H,
  i4V,

  l4N,
  l4E,
  l4S,
  l4W,

  j4N,
  j4E,
  j4S,
  j4W,

  t4N,
  t4E,
  t4S,
  t4W,

  s4H,
  s4V,

  z4H,
  z4V,

  square2,

  i5H,
  i5V,
  plus5,

  square3,
}

class Piece {
  const Piece({required this.kind, required this.shape});

  final PieceKind kind;
  final PieceShape shape;

  int get cellCount => shape.length;

  @override
  String toString() => 'Piece(${kind.name}, $cellCount cells)';
}

abstract final class PieceCatalog {
  static final List<Piece> all = _buildCatalog();

  static Piece byKind(PieceKind kind) {
    for (final p in all) {
      if (p.kind == kind) return p;
    }
    throw StateError('PieceCatalog: missing kind $kind');
  }

  static List<Piece> _buildCatalog() {
    PieceShape s(List<(int, int)> offsets) =>
        List<(int, int)>.unmodifiable(offsets);

    return List<Piece>.unmodifiable([
      Piece(kind: PieceKind.single, shape: s([(0, 0)])),

      Piece(kind: PieceKind.domino2H, shape: s([(0, 0), (0, 1)])),
      Piece(kind: PieceKind.domino2V, shape: s([(0, 0), (1, 0)])),

      Piece(kind: PieceKind.i3H, shape: s([(0, 0), (0, 1), (0, 2)])),
      Piece(kind: PieceKind.i3V, shape: s([(0, 0), (1, 0), (2, 0)])),

      // 3-cell corner: three of four cells of a 2×2.
      // N: X .   E: X X   S: X X   W: . X
      //    X X      X .      . X      X X
      Piece(kind: PieceKind.corner3N, shape: s([(0, 0), (1, 0), (1, 1)])),
      Piece(kind: PieceKind.corner3E, shape: s([(0, 0), (0, 1), (1, 0)])),
      Piece(kind: PieceKind.corner3S, shape: s([(0, 0), (0, 1), (1, 1)])),
      Piece(kind: PieceKind.corner3W, shape: s([(0, 1), (1, 0), (1, 1)])),

      Piece(kind: PieceKind.i4H, shape: s([(0, 0), (0, 1), (0, 2), (0, 3)])),
      Piece(kind: PieceKind.i4V, shape: s([(0, 0), (1, 0), (2, 0), (3, 0)])),

      // L tetromino, 4 rotations.
      // N: X .    E: X X X    S: X X    W: . . X
      //    X .       X . .       . X       X X X
      //    X X                   . X
      Piece(kind: PieceKind.l4N, shape: s([(0, 0), (1, 0), (2, 0), (2, 1)])),
      Piece(kind: PieceKind.l4E, shape: s([(0, 0), (0, 1), (0, 2), (1, 0)])),
      Piece(kind: PieceKind.l4S, shape: s([(0, 0), (0, 1), (1, 1), (2, 1)])),
      Piece(kind: PieceKind.l4W, shape: s([(0, 2), (1, 0), (1, 1), (1, 2)])),

      // J tetromino (mirror of L), 4 rotations.
      // N: . X    E: X . .    S: X X    W: X X X
      //    . X       X X X       X .       . . X
      //    X X                   X .
      Piece(kind: PieceKind.j4N, shape: s([(0, 1), (1, 1), (2, 0), (2, 1)])),
      Piece(kind: PieceKind.j4E, shape: s([(0, 0), (1, 0), (1, 1), (1, 2)])),
      Piece(kind: PieceKind.j4S, shape: s([(0, 0), (0, 1), (1, 0), (2, 0)])),
      Piece(kind: PieceKind.j4W, shape: s([(0, 0), (0, 1), (0, 2), (1, 2)])),

      // T tetromino, 4 rotations.
      // N: X X X    E: X .    S: . X .    W: . X
      //    . X .       X X       X X X       X X
      //                X .                   . X
      Piece(kind: PieceKind.t4N, shape: s([(0, 0), (0, 1), (0, 2), (1, 1)])),
      Piece(kind: PieceKind.t4E, shape: s([(0, 0), (1, 0), (1, 1), (2, 0)])),
      Piece(kind: PieceKind.t4S, shape: s([(0, 1), (1, 0), (1, 1), (1, 2)])),
      Piece(kind: PieceKind.t4W, shape: s([(0, 1), (1, 0), (1, 1), (2, 1)])),

      // S tetromino, 2 orientations.
      // H: . X X    V: X .
      //    X X .       X X
      //                . X
      Piece(kind: PieceKind.s4H, shape: s([(0, 1), (0, 2), (1, 0), (1, 1)])),
      Piece(kind: PieceKind.s4V, shape: s([(0, 0), (1, 0), (1, 1), (2, 1)])),

      // Z tetromino, 2 orientations.
      // H: X X .    V: . X
      //    . X X       X X
      //                X .
      Piece(kind: PieceKind.z4H, shape: s([(0, 0), (0, 1), (1, 1), (1, 2)])),
      Piece(kind: PieceKind.z4V, shape: s([(0, 1), (1, 0), (1, 1), (2, 0)])),

      Piece(
        kind: PieceKind.square2,
        shape: s([(0, 0), (0, 1), (1, 0), (1, 1)]),
      ),

      Piece(
        kind: PieceKind.i5H,
        shape: s([(0, 0), (0, 1), (0, 2), (0, 3), (0, 4)]),
      ),
      Piece(
        kind: PieceKind.i5V,
        shape: s([(0, 0), (1, 0), (2, 0), (3, 0), (4, 0)]),
      ),
      Piece(
        kind: PieceKind.plus5,
        shape: s([(0, 1), (1, 0), (1, 1), (1, 2), (2, 1)]),
      ),

      Piece(
        kind: PieceKind.square3,
        shape: s([
          (0, 0),
          (0, 1),
          (0, 2),
          (1, 0),
          (1, 1),
          (1, 2),
          (2, 0),
          (2, 1),
          (2, 2),
        ]),
      ),
    ]);
  }
}
