import 'package:test/test.dart';
import 'package:words_of_light_game/game/board/board_logic.dart';

final PieceShape _single = <(int, int)>[(0, 0)];
final PieceShape _square2 = <(int, int)>[(0, 0), (0, 1), (1, 0), (1, 1)];
final PieceShape _square3 = <(int, int)>[
  (0, 0),
  (0, 1),
  (0, 2),
  (1, 0),
  (1, 1),
  (1, 2),
  (2, 0),
  (2, 1),
  (2, 2),
];
final PieceShape _lShape = <(int, int)>[(0, 0), (1, 0), (2, 0), (2, 1)];
final PieceShape _iHorizontal5 = <(int, int)>[
  (0, 0),
  (0, 1),
  (0, 2),
  (0, 3),
  (0, 4),
];
final PieceShape _plus = <(int, int)>[
  (-1, 0),
  (0, -1),
  (0, 0),
  (0, 1),
  (1, 0),
];
final PieceShape _horiz2 = <(int, int)>[(0, 0), (0, 1)];

Board _b(List<String> rows) {
  assert(
      rows.length == BoardLogic.size, 'need exactly ${BoardLogic.size} rows');
  return [
    for (final row in rows)
      [
        for (final ch in row.split('')) _parseCell(ch),
      ],
  ];
}

bool _parseCell(String ch) {
  assert(ch == '.' || ch == 'X', 'cell must be "." or "X", got "$ch"');
  return ch == 'X';
}

Board _snapshot(Board b) => [
      for (final row in b) [...row]
    ];

Board _allFilled() => List<List<bool>>.generate(
      BoardLogic.size,
      (_) => List<bool>.filled(BoardLogic.size, true),
    );

int _countFilled(Board b) {
  var n = 0;
  for (final row in b) {
    for (final cell in row) {
      if (cell) n++;
    }
  }
  return n;
}

void main() {
  group('BoardLogic.emptyBoard', () {
    test('returns an 8x8 grid of all false', () {
      final b = BoardLogic.emptyBoard();
      expect(b.length, BoardLogic.size);
      for (final row in b) {
        expect(row.length, BoardLogic.size);
        expect(row.every((cell) => !cell), isTrue);
      }
    });

    test('rows are independent — mutating one does not affect others', () {
      final b = BoardLogic.emptyBoard();
      b[0][0] = true;
      expect(b[1][0], isFalse);
      expect(b[7][7], isFalse);
      expect(_countFilled(b), 1);
    });
  });

  group('BoardLogic.isValidPlacement', () {
    test('1x1 at (0,0) on empty board → true', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _single, 0, 0),
        isTrue,
      );
    });

    test('1x1 at (7,7) on empty board → true (corner)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _single, 7, 7),
        isTrue,
      );
    });

    test('1x1 at (-1, 0) → false (negative row)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _single, -1, 0),
        isFalse,
      );
    });

    test('1x1 at (0, -1) → false (negative col)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _single, 0, -1),
        isFalse,
      );
    });

    test('1x1 at (8, 0) → false (off bottom)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _single, 8, 0),
        isFalse,
      );
    });

    test('1x1 at (0, 8) → false (off right)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _single, 0, 8),
        isFalse,
      );
    });

    test('2x2 at (6, 6) → true (exact corner fit)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _square2, 6, 6),
        isTrue,
      );
    });

    test('2x2 at (7, 7) → false (overflows)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _square2, 7, 7),
        isFalse,
      );
    });

    test('L-shape at (0, 0) → true', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _lShape, 0, 0),
        isTrue,
      );
    });

    test('L-shape at (6, 0) → false (offset (2,0) lands at row 8)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _lShape, 6, 0),
        isFalse,
      );
    });

    test('1x1 on a filled cell → false', () {
      final board = BoardLogic.emptyBoard();
      board[3][3] = true;
      expect(BoardLogic.isValidPlacement(board, _single, 3, 3), isFalse);
    });

    test('2-cell horiz piece overlapping one filled cell → false', () {
      final board = BoardLogic.emptyBoard();
      board[0][1] = true;
      expect(BoardLogic.isValidPlacement(board, _horiz2, 0, 0), isFalse);
    });

    test('I-piece (1x5) at (0, 0) → true', () {
      expect(
        BoardLogic.isValidPlacement(
          BoardLogic.emptyBoard(),
          _iHorizontal5,
          0,
          0,
        ),
        isTrue,
      );
    });

    test('I-piece (1x5) at (0, 3) → true (last cell at col 7)', () {
      expect(
        BoardLogic.isValidPlacement(
          BoardLogic.emptyBoard(),
          _iHorizontal5,
          0,
          3,
        ),
        isTrue,
      );
    });

    test('I-piece (1x5) at (0, 4) → false (last cell would be at col 8)', () {
      expect(
        BoardLogic.isValidPlacement(
          BoardLogic.emptyBoard(),
          _iHorizontal5,
          0,
          4,
        ),
        isFalse,
      );
    });

    test('plus-shape at center (4, 4) → true', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _plus, 4, 4),
        isTrue,
      );
    });

    test('plus-shape at (0, 4) → false (negative row offset goes OOB)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _plus, 0, 4),
        isFalse,
      );
    });

    test('plus-shape at (4, 0) → false (negative col offset goes OOB)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), _plus, 4, 0),
        isFalse,
      );
    });

    test('empty shape on empty board → true (vacuous)', () {
      expect(
        BoardLogic.isValidPlacement(BoardLogic.emptyBoard(), const [], 0, 0),
        isTrue,
      );
    });

    test('does not mutate input board', () {
      final board = BoardLogic.emptyBoard();
      board[2][2] = true;
      final snap = _snapshot(board);
      BoardLogic.isValidPlacement(board, _square2, 1, 1);
      BoardLogic.isValidPlacement(board, _square2, 2, 2);
      expect(board, snap);
    });
  });

  group('BoardLogic.placePiece', () {
    test('places a single cell at the anchor', () {
      final result =
          BoardLogic.placePiece(BoardLogic.emptyBoard(), _single, 3, 4);
      expect(result[3][4], isTrue);
      expect(_countFilled(result), 1);
    });

    test('places a 2x2 square — exactly 4 cells filled', () {
      final result =
          BoardLogic.placePiece(BoardLogic.emptyBoard(), _square2, 0, 0);
      expect(result[0][0], isTrue);
      expect(result[0][1], isTrue);
      expect(result[1][0], isTrue);
      expect(result[1][1], isTrue);
      expect(_countFilled(result), 4);
    });

    test('places an L-shape at (2, 3) — exactly the L cells filled', () {
      final result =
          BoardLogic.placePiece(BoardLogic.emptyBoard(), _lShape, 2, 3);
      // L offsets: (0,0), (1,0), (2,0), (2,1) → from anchor (2,3):
      expect(result[2][3], isTrue);
      expect(result[3][3], isTrue);
      expect(result[4][3], isTrue);
      expect(result[4][4], isTrue);
      expect(_countFilled(result), 4);
    });

    test('plus-shape at (4, 4) fills the 5 plus cells', () {
      final result =
          BoardLogic.placePiece(BoardLogic.emptyBoard(), _plus, 4, 4);
      expect(result[3][4], isTrue);
      expect(result[4][3], isTrue);
      expect(result[4][4], isTrue);
      expect(result[4][5], isTrue);
      expect(result[5][4], isTrue);
      expect(_countFilled(result), 5);
    });

    test('returns a new board (different instance from input)', () {
      final input = BoardLogic.emptyBoard();
      final output = BoardLogic.placePiece(input, _single, 0, 0);
      expect(identical(input, output), isFalse);
    });

    test('does not mutate the input board', () {
      final input = BoardLogic.emptyBoard();
      final snap = _snapshot(input);
      BoardLogic.placePiece(input, _square2, 3, 3);
      expect(input, snap);
    });

    test('stacking: piece A then piece B both present in final board', () {
      final b1 = BoardLogic.placePiece(BoardLogic.emptyBoard(), _single, 0, 0);
      final b2 = BoardLogic.placePiece(b1, _square2, 6, 6);
      expect(b2[0][0], isTrue);
      expect(b2[6][6], isTrue);
      expect(b2[6][7], isTrue);
      expect(b2[7][6], isTrue);
      expect(b2[7][7], isTrue);
      expect(_countFilled(b2), 5);
      // b1 must remain unchanged by the second placement
      expect(_countFilled(b1), 1);
    });

    test('asserts on invalid placement (overlap)', () {
      final board = BoardLogic.emptyBoard();
      board[3][3] = true;
      expect(
        () => BoardLogic.placePiece(board, _single, 3, 3),
        throwsA(isA<AssertionError>()),
      );
    });

    test('asserts on invalid placement (out of bounds)', () {
      expect(
        () => BoardLogic.placePiece(BoardLogic.emptyBoard(), _single, 8, 0),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('BoardLogic.clearLines', () {
    test('empty board → no clears, returns equivalent board', () {
      final input = BoardLogic.emptyBoard();
      final (newBoard, rows, cols) = BoardLogic.clearLines(input);
      expect(rows, 0);
      expect(cols, 0);
      expect(newBoard, _snapshot(input));
    });

    test('single full row at row 0 → row cleared, count (1, 0)', () {
      final board = _b([
        'XXXXXXXX',
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
      ]);
      final (newBoard, rows, cols) = BoardLogic.clearLines(board);
      expect(rows, 1);
      expect(cols, 0);
      expect(newBoard[0].every((c) => !c), isTrue);
      // other rows untouched (all empty in this fixture)
      for (var r = 1; r < BoardLogic.size; r++) {
        expect(newBoard[r].every((c) => !c), isTrue);
      }
    });

    test('single full column at col 0 → col cleared, count (0, 1)', () {
      final board = _b([
        'X.......',
        'X.......',
        'X.......',
        'X.......',
        'X.......',
        'X.......',
        'X.......',
        'X.......',
      ]);
      final (newBoard, rows, cols) = BoardLogic.clearLines(board);
      expect(rows, 0);
      expect(cols, 1);
      for (var r = 0; r < BoardLogic.size; r++) {
        expect(newBoard[r][0], isFalse);
      }
    });

    test('rows 0 and 7 both full → counts (2, 0)', () {
      final board = _b([
        'XXXXXXXX',
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
        'XXXXXXXX',
      ]);
      final (newBoard, rows, cols) = BoardLogic.clearLines(board);
      expect(rows, 2);
      expect(cols, 0);
      expect(newBoard[0].every((c) => !c), isTrue);
      expect(newBoard[7].every((c) => !c), isTrue);
    });

    test('cols 0 and 7 both full → counts (0, 2)', () {
      final board = _b([
        'X......X',
        'X......X',
        'X......X',
        'X......X',
        'X......X',
        'X......X',
        'X......X',
        'X......X',
      ]);
      final (newBoard, rows, cols) = BoardLogic.clearLines(board);
      expect(rows, 0);
      expect(cols, 2);
      for (var r = 0; r < BoardLogic.size; r++) {
        expect(newBoard[r][0], isFalse);
        expect(newBoard[r][7], isFalse);
      }
    });

    test('row 3 + col 3 simultaneously full → counts (1, 1), both cleared', () {
      final board = _b([
        '...X....',
        '...X....',
        '...X....',
        'XXXXXXXX',
        '...X....',
        '...X....',
        '...X....',
        '...X....',
      ]);
      final (newBoard, rows, cols) = BoardLogic.clearLines(board);
      expect(rows, 1);
      expect(cols, 1);
      // row 3 entirely empty
      expect(newBoard[3].every((c) => !c), isTrue);
      // col 3 entirely empty
      for (var r = 0; r < BoardLogic.size; r++) {
        expect(newBoard[r][3], isFalse);
      }
      // intersection at (3, 3) is empty
      expect(newBoard[3][3], isFalse);
      // no stray cells anywhere
      expect(_countFilled(newBoard), 0);
    });

    test('multiple rows + cols cleared, non-line cells remain', () {
      // Rows 0 and 4 are full. Cols 0 and 7 are full.
      // Stray X at (1, 3) is NOT on a full row/col → must remain.
      final board = _b([
        'XXXXXXXX',
        'X..X...X',
        'X......X',
        'X......X',
        'XXXXXXXX',
        'X......X',
        'X......X',
        'X......X',
      ]);
      final (newBoard, rows, cols) = BoardLogic.clearLines(board);
      expect(rows, 2);
      expect(cols, 2);
      // stray cell preserved
      expect(newBoard[1][3], isTrue);
      // full rows cleared
      expect(newBoard[0].every((c) => !c), isTrue);
      expect(newBoard[4].every((c) => !c), isTrue);
      // full cols cleared
      for (var r = 0; r < BoardLogic.size; r++) {
        expect(newBoard[r][0], isFalse);
        expect(newBoard[r][7], isFalse);
      }
      // exactly one cell remains filled
      expect(_countFilled(newBoard), 1);
    });

    test('row missing one cell is NOT cleared', () {
      final board = _b([
        'XXXXXXX.',
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
      ]);
      final snap = _snapshot(board);
      final (newBoard, rows, cols) = BoardLogic.clearLines(board);
      expect(rows, 0);
      expect(cols, 0);
      expect(newBoard, snap);
    });

    test('does not mutate the input board', () {
      final board = _b([
        'XXXXXXXX',
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
      ]);
      final snap = _snapshot(board);
      BoardLogic.clearLines(board);
      expect(board, snap);
    });
  });

  group('BoardLogic.canPlaceAnywhere', () {
    test('1x1 on empty board → true', () {
      expect(
        BoardLogic.canPlaceAnywhere(BoardLogic.emptyBoard(), _single),
        isTrue,
      );
    });

    test('1x1 on fully filled board → false', () {
      expect(BoardLogic.canPlaceAnywhere(_allFilled(), _single), isFalse);
    });

    test('1x1 on board with one empty cell → true', () {
      final board = _allFilled();
      board[5][5] = false;
      expect(BoardLogic.canPlaceAnywhere(board, _single), isTrue);
    });

    test('2x2 on board with only one empty cell → false', () {
      final board = _allFilled();
      board[5][5] = false;
      expect(BoardLogic.canPlaceAnywhere(board, _square2), isFalse);
    });

    test('checkerboard: 2x2 cannot fit, but 1x1 can', () {
      final board = List<List<bool>>.generate(
        BoardLogic.size,
        (r) => List<bool>.generate(BoardLogic.size, (c) => (r + c).isOdd),
      );
      expect(BoardLogic.canPlaceAnywhere(board, _square2), isFalse);
      expect(BoardLogic.canPlaceAnywhere(board, _single), isTrue);
    });

    test('does not mutate input board', () {
      final board = _allFilled();
      board[3][3] = false;
      final snap = _snapshot(board);
      BoardLogic.canPlaceAnywhere(board, _square2);
      expect(board, snap);
    });
  });

  group('BoardLogic.isGameOver', () {
    test('empty board with valid pieces → false', () {
      expect(
        BoardLogic.isGameOver(
          BoardLogic.emptyBoard(),
          [_single, _square2, _lShape],
        ),
        isFalse,
      );
    });

    test('empty pieces list → true', () {
      expect(
        BoardLogic.isGameOver(BoardLogic.emptyBoard(), const []),
        isTrue,
      );
    });

    test('fully filled board with non-empty pieces → true', () {
      expect(
        BoardLogic.isGameOver(_allFilled(), [_single, _square2]),
        isTrue,
      );
    });

    test('board with one empty cell, single-cell piece → false', () {
      final board = _allFilled();
      board[2][2] = false;
      expect(BoardLogic.isGameOver(board, [_single]), isFalse);
    });

    test('board with one empty cell, only larger pieces → true', () {
      final board = _allFilled();
      board[2][2] = false;
      expect(BoardLogic.isGameOver(board, [_square2, _square3]), isTrue);
    });

    test('any single piece fitting is enough — returns false', () {
      final board = _allFilled();
      board[0][0] = false;
      // Only _single fits. _square2 and _square3 cannot.
      expect(
        BoardLogic.isGameOver(board, [_square2, _single, _square3]),
        isFalse,
      );
    });
  });
}
