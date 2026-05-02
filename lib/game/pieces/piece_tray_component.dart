import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:words_of_light_game/game/pieces/piece_component.dart';
import 'package:words_of_light_game/game/pieces/piece_model.dart';
import 'package:words_of_light_game/game/themes/theme_model.dart';
import 'package:words_of_light_game/utils/app_constants.dart';

/// Renders the 3-piece tray at the bottom of the screen. Recreates child
/// `PieceComponent`s on `updateTray` — pieces stay in their slots until
/// placed, when the slot becomes empty.
class PieceTrayComponent extends PositionComponent {
  PieceTrayComponent({
    required Vector2 traySize,
    required this.theme,
    required this.onDropped,
    required this.onDragMove,
    required List<Piece?> initialTray,
  })  : _tray = List<Piece?>.from(initialTray),
        super(size: traySize);

  final ThemeModel theme;
  final void Function(int trayIndex, Vector2 pieceAnchorCanvas) onDropped;
  final void Function(int trayIndex, Vector2 pieceAnchorCanvas) onDragMove;
  List<Piece?> _tray;

  /// Cell size used to render pieces. Smaller than board cells so pentominoes
  /// fit visually inside the tray slot.
  double get pieceCellSize => size.y * 0.18;

  @override
  Future<void> onLoad() async {
    _rebuild();
  }

  void updateTray(List<Piece?> newTray) {
    _tray = List<Piece?>.from(newTray);
    _rebuild();
  }

  void _rebuild() {
    children.whereType<PieceComponent>().toList().forEach(remove);
    final slotWidth = size.x / AppConstants.piecesPerTray;
    for (var i = 0; i < AppConstants.piecesPerTray; i++) {
      final piece = _tray.length > i ? _tray[i] : null;
      if (piece == null) continue;
      final pc = PieceComponent(
        piece: piece,
        trayIndex: i,
        cellSize: pieceCellSize,
        theme: theme,
        onDropped: onDropped,
        onDragMove: onDragMove,
      );
      pc.position = Vector2(
        slotWidth * i + (slotWidth - pc.size.x) / 2,
        (size.y - pc.size.y) / 2,
      );
      pc.rememberRestPosition();
      add(pc);
    }
  }

  @override
  void render(Canvas canvas) {
    final bg = Paint()..color = theme.background.withValues(alpha: 0.5);
    final radius = Radius.circular(size.y * 0.10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        radius,
      ),
      bg,
    );
  }
}
