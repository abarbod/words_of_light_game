import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:words_of_light_game/game/block_blast_game.dart';
import 'package:words_of_light_game/game/themes/theme_provider.dart';
import 'package:words_of_light_game/providers/game_state.dart';
import 'package:words_of_light_game/providers/game_state_provider.dart';
import 'package:words_of_light_game/providers/high_score_provider.dart';
import 'package:words_of_light_game/utils/app_colors.dart';
import 'package:words_of_light_game/utils/app_constants.dart';
import 'package:words_of_light_game/widgets/game_over_overlay.dart';
import 'package:words_of_light_game/widgets/pause_overlay.dart';
import 'package:words_of_light_game/widgets/score_display.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  BlockBlastGame? _game;
  int _lastSyncSignature = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Force a clean game state when entering the screen.
      ref.read(gameStateProvider.notifier).newGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(activeThemeProvider);
    final state = ref.watch(gameStateProvider);

    _game ??= BlockBlastGame(
      theme: theme,
      initialBoard: state.board,
      initialTray: state.tray,
      onTryPlace: (trayIndex, row, col) {
        return ref
            .read(gameStateProvider.notifier)
            .placePiece(trayIndex, row, col);
      },
    );

    final newSignature = Object.hash(state.board.hashCode, state.tray.length,
        state.piecesPlacedTotal, state.continuesUsed);
    if (newSignature != _lastSyncSignature) {
      _lastSyncSignature = newSignature;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _game?.syncState(board: state.board, tray: state.tray);
      });
    }

    // Persist high score on game over.
    ref.listen<GameState>(gameStateProvider, (prev, next) {
      if (next.status is GameOver && (prev?.status is! GameOver)) {
        unawaited(
          ref.read(highScoreProvider.notifier).submit(next.score),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          GameWidget(game: _game!),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.home, color: AppColors.textPrimary),
                  onPressed: () => context.go(AppConstants.routeHome),
                ),
                IconButton(
                  icon: Icon(
                    state.isPaused ? Icons.play_arrow : Icons.pause,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () {
                    final n = ref.read(gameStateProvider.notifier);
                    if (state.isPaused) {
                      n.resume();
                    } else {
                      n.pause();
                    }
                  },
                ),
              ],
            ),
          ),
          const Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: ScoreDisplay(),
          ),
          PauseOverlay(onExit: () => context.go(AppConstants.routeHome)),
          GameOverOverlay(onExit: () => context.go(AppConstants.routeHome)),
        ],
      ),
    );
  }
}
