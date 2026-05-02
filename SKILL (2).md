---
name: flame-game-dev
description: >
  Flame 1.x game engine patterns for Flutter. Activate when working on game
  components, board rendering, piece drag, animations, effects, or anything
  inside the Flame game canvas. Covers Component system, Effects, DragCallbacks,
  CameraComponent, and Flame+Riverpod bridge.
---

# Flame 1.x Patterns — Block Blast Arabic

## Component Lifecycle
```dart
class BoardComponent extends PositionComponent {
  static const int gridSize = 8;
  late double cellSize;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Load assets here — never in render()
    cellSize = size.x / gridSize;
    // Add child components
    for (var r = 0; r < gridSize; r++) {
      for (var c = 0; c < gridSize; c++) {
        add(CellComponent(row: r, col: c, cellSize: cellSize));
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // Pure render only — no state changes here
    _drawGrid(canvas);
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Per-frame logic only — no heavy computation
  }
}
```

## Flame Effects (Game Animations)
```dart
// Cell fill pop on piece placement
void animateCellPlace(CellComponent cell) {
  cell.add(
    ScaleEffect.to(
      Vector2.all(1.0),
      EffectController(duration: 0.08),
    )..onFinishCallback = () => cell.scale = Vector2.all(1.0),
  );
}

// Row clear flash + disappear
void animateRowClear(List<CellComponent> cells) {
  for (final cell in cells) {
    cell.add(SequenceEffect([
      ColorEffect(Colors.white, EffectController(duration: 0.1)),
      ScaleEffect.to(Vector2.zero(), EffectController(duration: 0.2)),
      RemoveEffect(),
    ]));
  }
}

// Combo float-up text
void showCombo(int multiplier, Vector2 position) {
  final label = TextComponent(
    text: 'x${toArabicNumerals(multiplier)}',
    textRenderer: TextPaint(style: TextStyle(color: Colors.amber, fontSize: 32)),
    position: position,
  );
  label.add(MoveEffect.by(
    Vector2(0, -80),
    EffectController(duration: 0.6, curve: Curves.easeOut),
  ));
  label.add(OpacityEffect.fadeOut(EffectController(startDelay: 0.3, duration: 0.3)));
  label.add(RemoveEffect(delay: 0.65));
  add(label);
}
```

## Drag and Drop (Piece Placement)
```dart
class PieceComponent extends PositionComponent with DragCallbacks {
  final PieceModel piece;
  Vector2? _dragStartOffset;
  bool _isDragging = false;

  @override
  void onDragStart(DragStartEvent event) {
    _dragStartOffset = position.clone();
    _isDragging = true;
    priority = 100;  // render on top while dragging
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    position += event.localDelta;
    // Show ghost preview on board
    final boardPos = _toBoardCoords(position);
    parent?.boardComponent.showGhostAt(boardPos, piece.shape);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    final boardPos = _toBoardCoords(position);
    final placed = parent?.tryPlacePiece(piece, boardPos);
    if (!placed) {
      // Snap back to tray with animation
      add(MoveEffect.to(
        _dragStartOffset!,
        EffectController(duration: 0.15, curve: Curves.easeOut),
      ));
    }
    _isDragging = false;
    priority = 0;
  }

  // Convert Flame canvas coords → board grid (row, col)
  (int row, int col) _toBoardCoords(Vector2 pos) {
    final board = parent?.boardComponent;
    final relative = pos - board!.position;
    final col = (relative.x / board.cellSize).floor();
    final row = (relative.y / board.cellSize).floor();
    return (row.clamp(0, 7), col.clamp(0, 7));
  }
}
```

## Camera Setup (Fixed Board)
```dart
@override
Future<void> onLoad() async {
  await super.onLoad();
  // Fixed camera — board fills 85% of screen width
  final boardSize = size.x * 0.85;
  camera.viewport = FixedResolutionViewport(
    resolution: Vector2(boardSize, boardSize + 200), // board + tray
  );

  final board = BoardComponent()
    ..size = Vector2.all(boardSize)
    ..position = Vector2((size.x - boardSize) / 2, 50);
  add(board);
}
```

## Flame + Flutter Widget Overlay (Score / Game Over)
```dart
// In FlameGame — expose stream for Flutter overlays
final _scoreController = StreamController<int>.broadcast();
Stream<int> get scoreStream => _scoreController.stream;

void _updateScore(int newScore) {
  _score = newScore;
  _scoreController.add(newScore);  // Flutter widgets listen to this
}

// In GameScreen Flutter widget:
GameWidget(
  game: game,
  overlayBuilderMap: {
    'score': (context, game) => ScoreOverlay(stream: game.scoreStream),
    'gameOver': (context, game) => GameOverOverlay(score: game.score),
  },
)

// To show overlay from game code:
overlays.add('gameOver');
```

## Asset Loading Pattern
```dart
@override
Future<void> onLoad() async {
  await super.onLoad();
  // Load ALL assets upfront — never lazy load in render/update
  await images.loadAll([
    'tiles/zellige/cell_filled.png',
    'tiles/qufi/cell_filled.png',
    'tiles/ottoman/cell_filled.png',
  ]);
  // Now safe to use in components
}
```

## Event System (Component Communication)
```dart
// Define events — no direct sibling references
class PiecePlacedEvent extends Event {
  final PieceModel piece;
  final int row, col;
  PiecePlacedEvent(this.piece, this.row, this.col);
}

// Board listens for events from tray
class BoardComponent extends Component with EventHandler {
  @override
  void onEvent(Event event) {
    if (event is PiecePlacedEvent) {
      _handlePlacement(event.piece, event.row, event.col);
    }
  }
}

// Tray fires events — no direct board reference
class PieceTrayComponent extends Component {
  void _onPiecePlaced(PieceModel piece, int row, int col) {
    parent?.propagateToChildren(PiecePlacedEvent(piece, row, col));
  }
}
```

## Performance Notes
- Never allocate objects in `render()` or `update()` — causes GC jank
- Use object pooling for frequently created/destroyed components (effects)
- `priority` property controls render order — higher = rendered on top
- `CameraComponent` with `FixedResolutionViewport` ensures consistent layout across screen sizes
- Flame runs at 60fps — `update(dt)` logic must complete in < 16ms
