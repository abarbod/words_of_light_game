import 'package:flutter/foundation.dart';
import 'package:words_of_light_game/game/board/board_logic.dart';
import 'package:words_of_light_game/game/pieces/piece_model.dart';

sealed class GameStatus {
  const GameStatus();
}

final class GamePlaying extends GameStatus {
  const GamePlaying();
}

final class GamePaused extends GameStatus {
  const GamePaused();
}

final class GameOver extends GameStatus {
  const GameOver({required this.finalScore, required this.canContinue});
  final int finalScore;
  final bool canContinue;
}

@immutable
class GameState {
  const GameState({
    required this.board,
    required this.tray,
    required this.score,
    required this.lastCombo,
    required this.linesClearedTotal,
    required this.piecesPlacedTotal,
    required this.continuesUsed,
    required this.status,
  });

  /// The 8×8 grid. `true` = filled.
  final Board board;

  /// 3-piece tray. `null` slots have been placed and not yet replenished.
  /// PRD §5.2 — all 3 must be placed before a new set is generated.
  final List<Piece?> tray;

  final int score;
  final int lastCombo;
  final int linesClearedTotal;
  final int piecesPlacedTotal;
  final int continuesUsed;
  final GameStatus status;

  bool get isPlaying => status is GamePlaying;
  bool get isPaused => status is GamePaused;
  bool get isGameOver => status is GameOver;

  GameState copyWith({
    Board? board,
    List<Piece?>? tray,
    int? score,
    int? lastCombo,
    int? linesClearedTotal,
    int? piecesPlacedTotal,
    int? continuesUsed,
    GameStatus? status,
  }) {
    return GameState(
      board: board ?? this.board,
      tray: tray ?? this.tray,
      score: score ?? this.score,
      lastCombo: lastCombo ?? this.lastCombo,
      linesClearedTotal: linesClearedTotal ?? this.linesClearedTotal,
      piecesPlacedTotal: piecesPlacedTotal ?? this.piecesPlacedTotal,
      continuesUsed: continuesUsed ?? this.continuesUsed,
      status: status ?? this.status,
    );
  }
}
