import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:words_of_light_game/game/board/board_logic.dart';
import 'package:words_of_light_game/game/board/cell_component.dart';
import 'package:words_of_light_game/game/themes/theme_model.dart';

/// Renders the 8×8 board. Owns one `CellComponent` per cell. State updates
/// flow in via `updateBoard` — never read state internally.
class BoardComponent extends PositionComponent {
  BoardComponent({
    required Vector2 boardSize,
    required this.theme,
    required Board initialBoard,
  })  : _board = initialBoard,
        super(size: boardSize);

  final ThemeModel theme;
  Board _board;
  final List<List<CellComponent>> _cells = [];

  Board get board => _board;

  double get cellExtent => size.x / BoardLogic.size;

  @override
  Future<void> onLoad() async {
    final ext = cellExtent;
    final cs = Vector2.all(ext);
    for (var r = 0; r < BoardLogic.size; r++) {
      final rowCells = <CellComponent>[];
      for (var c = 0; c < BoardLogic.size; c++) {
        final cell = CellComponent(
          row: r,
          col: c,
          cellSize: cs,
          theme: theme,
        )
          ..position = Vector2(c * ext, r * ext)
          ..filled = _board[r][c];
        rowCells.add(cell);
        add(cell);
      }
      _cells.add(rowCells);
    }
  }

  void updateBoard(Board newBoard) {
    _board = newBoard;
    if (_cells.isEmpty) return;
    for (var r = 0; r < BoardLogic.size; r++) {
      for (var c = 0; c < BoardLogic.size; c++) {
        _cells[r][c].filled = newBoard[r][c];
      }
    }
  }

  void clearHighlights() {
    for (final row in _cells) {
      for (final cell in row) {
        cell.highlight = false;
      }
    }
  }

  void setHighlights(Set<(int, int)> cells) {
    clearHighlights();
    for (final (r, c) in cells) {
      if (r < 0 || r >= BoardLogic.size) continue;
      if (c < 0 || c >= BoardLogic.size) continue;
      _cells[r][c].highlight = true;
    }
  }

  @override
  void renderTree(Canvas canvas) {
    super.renderTree(canvas);
    final paint = Paint()
      ..color = theme.gridLine
      ..strokeWidth = 1;
    final ext = cellExtent;
    canvas.save();
    canvas.translate(position.x, position.y);
    for (var i = 0; i <= BoardLogic.size; i++) {
      canvas
        ..drawLine(Offset(i * ext, 0), Offset(i * ext, size.y), paint)
        ..drawLine(Offset(0, i * ext), Offset(size.x, i * ext), paint);
    }
    canvas.restore();
  }

  /// Convert a point in parent (canvas) coordinates to a `(row, col)` cell.
  /// Returns null if outside the board.
  (int, int)? cellAtCanvasPoint(Vector2 canvasPoint) {
    final localX = canvasPoint.x - position.x;
    final localY = canvasPoint.y - position.y;
    if (localX < 0 || localY < 0 || localX >= size.x || localY >= size.y) {
      return null;
    }
    final ext = cellExtent;
    final c = (localX / ext).floor();
    final r = (localY / ext).floor();
    if (r < 0 || r >= BoardLogic.size) return null;
    if (c < 0 || c >= BoardLogic.size) return null;
    return (r, c);
  }
}
