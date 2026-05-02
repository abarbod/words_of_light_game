import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:words_of_light_game/game/board/board_component.dart';
import 'package:words_of_light_game/game/board/board_logic.dart';
import 'package:words_of_light_game/game/pieces/piece_component.dart';
import 'package:words_of_light_game/game/pieces/piece_model.dart';
import 'package:words_of_light_game/game/pieces/piece_tray_component.dart';
import 'package:words_of_light_game/game/themes/theme_model.dart';

/// Root Flame game. Stays thin — just mounts board + tray and routes drag
/// events back to a callback (which the GameScreen wires into Riverpod).
class BlockBlastGame extends FlameGame {
  BlockBlastGame({
    required this.theme,
    required Board initialBoard,
    required List<Piece?> initialTray,
    required this.onTryPlace,
  })  : _initialBoard = initialBoard,
        _initialTray = initialTray;

  final ThemeModel theme;
  Board _initialBoard;
  List<Piece?> _initialTray;

  /// Returns true if the placement was accepted.
  final bool Function(int trayIndex, int row, int col) onTryPlace;

  late BoardComponent _board;
  late PieceTrayComponent _tray;

  @override
  Color backgroundColor() => theme.background;

  @override
  Future<void> onLoad() async {
    final boardExtent = size.x * 0.92;
    final boardSize = Vector2.all(boardExtent);
    final boardTopLeft = Vector2(
      (size.x - boardExtent) / 2,
      size.y * 0.12,
    );

    _board = BoardComponent(
      boardSize: boardSize,
      theme: theme,
      initialBoard: _initialBoard,
    )..position = boardTopLeft;

    final trayHeight = size.y * 0.20;
    _tray = PieceTrayComponent(
      traySize: Vector2(boardExtent, trayHeight),
      theme: theme,
      initialTray: _initialTray,
      onDropped: _handleDropped,
      onDragMove: _handleDragMove,
    )..position = Vector2(
        boardTopLeft.x,
        boardTopLeft.y + boardExtent + size.y * 0.04,
      );

    await addAll([_board, _tray]);
  }

  void syncState({required Board board, required List<Piece?> tray}) {
    _initialBoard = board;
    _initialTray = tray;
    _board.updateBoard(board);
    _tray.updateTray(tray);
    _board.clearHighlights();
  }

  void _handleDragMove(int trayIndex, Vector2 pieceAnchorCanvas) {
    final cell = _board.cellAtCanvasPoint(pieceAnchorCanvas);
    final tray = _initialTray;
    if (cell == null || trayIndex >= tray.length || tray[trayIndex] == null) {
      _board.clearHighlights();
      return;
    }
    final piece = tray[trayIndex]!;
    final (r, c) = cell;
    if (!BoardLogic.isValidPlacement(_initialBoard, piece.shape, r, c)) {
      _board.clearHighlights();
      return;
    }
    _board.setHighlights({
      for (final (dr, dc) in piece.shape) (r + dr, c + dc),
    });
  }

  void _handleDropped(int trayIndex, Vector2 pieceAnchorCanvas) {
    _board.clearHighlights();
    final cell = _board.cellAtCanvasPoint(pieceAnchorCanvas);
    if (cell == null) {
      _snapBack(trayIndex);
      return;
    }
    final (r, c) = cell;
    final placed = onTryPlace(trayIndex, r, c);
    if (!placed) _snapBack(trayIndex);
    // If placed, GameScreen will call syncState which rebuilds the tray.
  }

  void _snapBack(int trayIndex) {
    for (final pc in _tray.children.whereType<PieceComponent>()) {
      if (pc.trayIndex == trayIndex) pc.snapBackToRest();
    }
  }
}
