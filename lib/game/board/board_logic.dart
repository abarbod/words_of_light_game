typedef Board = List<List<bool>>;
typedef PieceShape = List<(int row, int col)>;

abstract final class BoardLogic {
  static const int size = 8;

  static Board emptyBoard() {
    return List<List<bool>>.generate(
      size,
      (_) => List<bool>.filled(size, false),
    );
  }

  static bool isValidPlacement(
    Board board,
    PieceShape shape,
    int anchorRow,
    int anchorCol,
  ) {
    for (final (dr, dc) in shape) {
      final r = anchorRow + dr;
      final c = anchorCol + dc;
      if (r < 0 || r >= size || c < 0 || c >= size) return false;
      if (board[r][c]) return false;
    }
    return true;
  }

  static Board placePiece(
    Board board,
    PieceShape shape,
    int anchorRow,
    int anchorCol,
  ) {
    assert(
      isValidPlacement(board, shape, anchorRow, anchorCol),
      'placePiece called with invalid placement',
    );
    final next = <List<bool>>[
      for (final row in board) <bool>[...row],
    ];
    for (final (dr, dc) in shape) {
      next[anchorRow + dr][anchorCol + dc] = true;
    }
    return next;
  }

  static (Board, int, int) clearLines(Board board) {
    final fullRows = <int>[];
    for (var r = 0; r < size; r++) {
      var full = true;
      for (var c = 0; c < size; c++) {
        if (!board[r][c]) {
          full = false;
          break;
        }
      }
      if (full) fullRows.add(r);
    }

    final fullCols = <int>[];
    for (var c = 0; c < size; c++) {
      var full = true;
      for (var r = 0; r < size; r++) {
        if (!board[r][c]) {
          full = false;
          break;
        }
      }
      if (full) fullCols.add(c);
    }

    if (fullRows.isEmpty && fullCols.isEmpty) {
      return (board, 0, 0);
    }

    final next = <List<bool>>[
      for (final row in board) <bool>[...row],
    ];
    for (final r in fullRows) {
      for (var c = 0; c < size; c++) {
        next[r][c] = false;
      }
    }
    for (final c in fullCols) {
      for (var r = 0; r < size; r++) {
        next[r][c] = false;
      }
    }
    return (next, fullRows.length, fullCols.length);
  }

  static bool canPlaceAnywhere(Board board, PieceShape shape) {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (isValidPlacement(board, shape, r, c)) return true;
      }
    }
    return false;
  }

  static bool isGameOver(Board board, List<PieceShape> pieces) {
    if (pieces.isEmpty) return true;
    for (final piece in pieces) {
      if (canPlaceAnywhere(board, piece)) return false;
    }
    return true;
  }
}
