import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:words_of_light_game/game/pieces/piece_model.dart';
import 'package:words_of_light_game/game/themes/theme_model.dart';

/// Draggable piece. Top-left of the bounding box is the component's `position`.
/// The shape "anchor" (offset (0,0)) sits at `position + anchorLocal`.
class PieceComponent extends PositionComponent with DragCallbacks {
  PieceComponent({
    required this.piece,
    required this.trayIndex,
    required this.cellSize,
    required this.theme,
    required this.onDropped,
    required this.onDragMove,
  }) : super(size: _bboxSize(piece, cellSize));

  final Piece piece;
  final int trayIndex;
  final double cellSize;
  final ThemeModel theme;

  /// Called when the user releases the drag. `pieceAnchorCanvas` is the
  /// canvas-space position where the shape's (0,0) cell would sit.
  final void Function(int trayIndex, Vector2 pieceAnchorCanvas) onDropped;

  /// Called continuously during drag — used to render the ghost preview.
  final void Function(int trayIndex, Vector2 pieceAnchorCanvas) onDragMove;

  Vector2? _restPosition;

  static Vector2 _bboxSize(Piece piece, double cellSize) {
    if (piece.shape.isEmpty) return Vector2.all(cellSize);
    final first = piece.shape.first;
    var minR = first.$1;
    var maxR = first.$1;
    var minC = first.$2;
    var maxC = first.$2;
    for (final (r, c) in piece.shape) {
      if (r < minR) minR = r;
      if (r > maxR) maxR = r;
      if (c < minC) minC = c;
      if (c > maxC) maxC = c;
    }
    return Vector2(
      (maxC - minC + 1) * cellSize,
      (maxR - minR + 1) * cellSize,
    );
  }

  /// Local offset (within this component) of the shape's (0,0) cell.
  Vector2 get _anchorLocal {
    if (piece.shape.isEmpty) return Vector2.zero();
    var minR = piece.shape.first.$1;
    var minC = piece.shape.first.$2;
    for (final (r, c) in piece.shape) {
      if (r < minR) minR = r;
      if (c < minC) minC = c;
    }
    return Vector2(-minC * cellSize, -minR * cellSize);
  }

  void rememberRestPosition() {
    _restPosition = position.clone();
  }

  void snapBackToRest() {
    if (_restPosition != null) position = _restPosition!.clone();
  }

  Vector2 get pieceAnchorCanvas => position + _anchorLocal;

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = theme.filledBase;
    final radius = Radius.circular(cellSize * 0.15);
    final accent = Paint()..color = theme.accent.withValues(alpha: 0.4);
    final anchor = _anchorLocal;
    for (final (r, c) in piece.shape) {
      final rect = Rect.fromLTWH(
        anchor.x + c * cellSize + 2,
        anchor.y + r * cellSize + 2,
        cellSize - 4,
        cellSize - 4,
      );
      canvas
        ..drawRRect(RRect.fromRectAndRadius(rect, radius), paint)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              rect.left + cellSize * 0.18,
              rect.top + cellSize * 0.18,
              cellSize * 0.64,
              cellSize * 0.64,
            ),
            Radius.circular(cellSize * 0.08),
          ),
          accent,
        );
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    priority = 1000;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    position += event.localDelta;
    onDragMove(trayIndex, pieceAnchorCanvas);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    priority = 0;
    onDropped(trayIndex, pieceAnchorCanvas);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    priority = 0;
    snapBackToRest();
  }
}
