import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:words_of_light_game/game/themes/theme_model.dart';

/// Visual representation of a single board cell. State is push-only via
/// the `filled` setter — the cell never reads game state itself.
class CellComponent extends PositionComponent {
  CellComponent({
    required this.row,
    required this.col,
    required Vector2 cellSize,
    required this.theme,
  })  : _filled = false,
        super(size: cellSize);

  final int row;
  final int col;
  final ThemeModel theme;
  bool _filled;
  bool _highlight = false;

  bool get filled => _filled;
  set filled(bool value) => _filled = value;
  set highlight(bool value) => _highlight = value;

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(1, 1, size.x - 2, size.y - 2);
    final radius = Radius.circular(size.x * 0.15);
    final basePaint = Paint()
      ..color = _filled ? theme.filledBase : theme.emptyCell;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), basePaint);

    if (_filled) {
      final inner = Rect.fromLTWH(
        size.x * 0.18,
        size.y * 0.18,
        size.x * 0.64,
        size.y * 0.64,
      );
      final innerPaint = Paint()..color = theme.accent.withValues(alpha: 0.45);
      canvas.drawRRect(
        RRect.fromRectAndRadius(inner, Radius.circular(size.x * 0.08)),
        innerPaint,
      );
    } else if (_highlight) {
      final hi = Paint()
        ..color = theme.accent.withValues(alpha: 0.30)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), hi);
    }
  }
}
