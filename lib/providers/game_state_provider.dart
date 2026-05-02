import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:words_of_light_game/game/board/board_logic.dart';
import 'package:words_of_light_game/game/pieces/piece_generator.dart';
import 'package:words_of_light_game/game/pieces/piece_model.dart';
import 'package:words_of_light_game/providers/game_state.dart';
import 'package:words_of_light_game/utils/app_constants.dart';

part 'game_state_provider.g.dart';

@Riverpod(keepAlive: true)
class GameStateNotifier extends _$GameStateNotifier {
  late Random _rng;

  @override
  GameState build() {
    _rng = Random();
    return _freshGame();
  }

  GameState _freshGame() {
    final board = BoardLogic.emptyBoard();
    final pieces = PieceGenerator.generateSet(board: board, rng: _rng);
    return GameState(
      board: board,
      tray: pieces.cast<Piece?>().toList(growable: false),
      score: 0,
      lastCombo: 0,
      linesClearedTotal: 0,
      piecesPlacedTotal: 0,
      continuesUsed: 0,
      status: const GamePlaying(),
    );
  }

  void newGame({int? seed}) {
    if (seed != null) _rng = Random(seed);
    state = _freshGame();
  }

  void pause() {
    if (state.isPlaying) {
      state = state.copyWith(status: const GamePaused());
    }
  }

  void resume() {
    if (state.isPaused) {
      state = state.copyWith(status: const GamePlaying());
    }
  }

  /// Attempt to place the piece at `tray[trayIndex]` with anchor `(row, col)`.
  /// Returns true if placed; false if the placement is invalid or the piece
  /// is already used.
  bool placePiece(int trayIndex, int row, int col) {
    if (!state.isPlaying) return false;
    if (trayIndex < 0 || trayIndex >= state.tray.length) return false;
    final piece = state.tray[trayIndex];
    if (piece == null) return false;
    if (!BoardLogic.isValidPlacement(state.board, piece.shape, row, col)) {
      return false;
    }

    var nextBoard = BoardLogic.placePiece(state.board, piece.shape, row, col);
    var addedScore = piece.cellCount * AppConstants.pointsPerCellPlaced;

    final (clearedBoard, rowsCleared, colsCleared) =
        BoardLogic.clearLines(nextBoard);
    nextBoard = clearedBoard;
    final totalLines = rowsCleared + colsCleared;
    final multiplier = AppConstants.comboMultipliers[totalLines] ?? 1;
    addedScore += totalLines * AppConstants.pointsPerLineCleared * multiplier;

    final nextTray = List<Piece?>.from(state.tray, growable: false)
      ..[trayIndex] = null;

    final replenishedTray = nextTray.every((p) => p == null)
        ? PieceGenerator.generateSet(board: nextBoard, rng: _rng)
            .cast<Piece?>()
            .toList(growable: false)
        : nextTray;

    final remainingShapes = replenishedTray
        .whereType<Piece>()
        .map((p) => p.shape)
        .toList(growable: false);
    final gameOver = BoardLogic.isGameOver(nextBoard, remainingShapes);

    final newScore = state.score + addedScore;
    final canContinue = state.continuesUsed < AppConstants.maxContinuesPerGame;

    state = state.copyWith(
      board: nextBoard,
      tray: replenishedTray,
      score: newScore,
      lastCombo: totalLines,
      linesClearedTotal: state.linesClearedTotal + totalLines,
      piecesPlacedTotal: state.piecesPlacedTotal + 1,
      status: gameOver
          ? GameOver(finalScore: newScore, canContinue: canContinue)
          : const GamePlaying(),
    );
    return true;
  }

  /// Apply the rewarded-ad continue: clear N random filled cells, replenish
  /// tray if needed, and resume play.
  /// PRD §5.5 — max 1 continue per game session.
  void continueGame() {
    if (!state.isGameOver) return;
    if (state.continuesUsed >= AppConstants.maxContinuesPerGame) return;

    final filledCells = <(int, int)>[];
    for (var r = 0; r < BoardLogic.size; r++) {
      for (var c = 0; c < BoardLogic.size; c++) {
        if (state.board[r][c]) filledCells.add((r, c));
      }
    }
    filledCells.shuffle(_rng);
    final toClear =
        filledCells.take(AppConstants.continueCellsCleared).toList();
    final newBoard = [
      for (final row in state.board) [...row],
    ];
    for (final (r, c) in toClear) {
      newBoard[r][c] = false;
    }

    final remainingShapes = state.tray
        .whereType<Piece>()
        .map((p) => p.shape)
        .toList(growable: false);
    final replenished = remainingShapes.isEmpty ||
            BoardLogic.isGameOver(newBoard, remainingShapes)
        ? PieceGenerator.generateSet(board: newBoard, rng: _rng)
            .cast<Piece?>()
            .toList(growable: false)
        : state.tray;

    state = state.copyWith(
      board: newBoard,
      tray: replenished,
      continuesUsed: state.continuesUsed + 1,
      status: const GamePlaying(),
    );
  }
}
