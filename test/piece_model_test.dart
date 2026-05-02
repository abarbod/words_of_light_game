import 'package:test/test.dart';
import 'package:words_of_light_game/game/pieces/piece_model.dart';

void main() {
  group('PieceCatalog.all', () {
    test('contains exactly one piece per PieceKind value', () {
      expect(PieceCatalog.all.length, PieceKind.values.length);
      final seenKinds = <PieceKind>{};
      for (final piece in PieceCatalog.all) {
        expect(
          seenKinds.add(piece.kind),
          isTrue,
          reason: 'duplicate kind ${piece.kind}',
        );
      }
      expect(seenKinds, PieceKind.values.toSet());
    });

    test('every shape is non-empty', () {
      for (final p in PieceCatalog.all) {
        expect(p.shape, isNotEmpty, reason: '${p.kind} has empty shape');
      }
    });

    test('every shape is unmodifiable', () {
      for (final p in PieceCatalog.all) {
        expect(
          () => p.shape.add((9, 9)),
          throwsUnsupportedError,
          reason: '${p.kind} shape should be unmodifiable',
        );
      }
    });

    test('cell counts match expected family sizes', () {
      const expectedCellCount = <PieceKind, int>{
        PieceKind.single: 1,
        PieceKind.domino2H: 2,
        PieceKind.domino2V: 2,
        PieceKind.i3H: 3,
        PieceKind.i3V: 3,
        PieceKind.corner3N: 3,
        PieceKind.corner3E: 3,
        PieceKind.corner3S: 3,
        PieceKind.corner3W: 3,
        PieceKind.i4H: 4,
        PieceKind.i4V: 4,
        PieceKind.l4N: 4,
        PieceKind.l4E: 4,
        PieceKind.l4S: 4,
        PieceKind.l4W: 4,
        PieceKind.j4N: 4,
        PieceKind.j4E: 4,
        PieceKind.j4S: 4,
        PieceKind.j4W: 4,
        PieceKind.t4N: 4,
        PieceKind.t4E: 4,
        PieceKind.t4S: 4,
        PieceKind.t4W: 4,
        PieceKind.s4H: 4,
        PieceKind.s4V: 4,
        PieceKind.z4H: 4,
        PieceKind.z4V: 4,
        PieceKind.square2: 4,
        PieceKind.i5H: 5,
        PieceKind.i5V: 5,
        PieceKind.plus5: 5,
        PieceKind.square3: 9,
      };

      // Sanity: the table covers every kind so we don't silently drop one.
      expect(expectedCellCount.keys.toSet(), PieceKind.values.toSet());

      for (final kind in PieceKind.values) {
        expect(
          PieceCatalog.byKind(kind).cellCount,
          expectedCellCount[kind],
          reason: '$kind cell count mismatch',
        );
      }
    });

    test('every shape has unique cells (no duplicate offsets)', () {
      for (final p in PieceCatalog.all) {
        final unique = p.shape.toSet();
        expect(
          unique.length,
          p.shape.length,
          reason: '${p.kind} has duplicate offsets',
        );
      }
    });

    test('no two distinct kinds share the same set of offsets', () {
      final shapeKeys = <Set<(int, int)>>[];
      for (final p in PieceCatalog.all) {
        final key = p.shape.toSet();
        for (final prev in shapeKeys) {
          expect(
            key,
            isNot(prev),
            reason: '${p.kind} duplicates another piece shape',
          );
        }
        shapeKeys.add(key);
      }
    });
  });

  group('PieceCatalog.byKind', () {
    test('returns the piece with matching kind for every PieceKind value', () {
      for (final kind in PieceKind.values) {
        expect(PieceCatalog.byKind(kind).kind, kind);
      }
    });
  });

  group('Piece', () {
    test('cellCount equals shape length', () {
      for (final p in PieceCatalog.all) {
        expect(p.cellCount, p.shape.length);
      }
    });

    test('toString includes kind name and cell count', () {
      final piece = PieceCatalog.byKind(PieceKind.plus5);
      final str = piece.toString();
      expect(str, contains('plus5'));
      expect(str, contains('5 cells'));
    });
  });

  group('rotation sanity (T tetromino)', () {
    test('all 4 T orientations have 4 cells', () {
      for (final kind in [
        PieceKind.t4N,
        PieceKind.t4E,
        PieceKind.t4S,
        PieceKind.t4W,
      ]) {
        expect(PieceCatalog.byKind(kind).cellCount, 4);
      }
    });

    test('T rotations cover distinct shapes', () {
      final shapes = [
        PieceCatalog.byKind(PieceKind.t4N).shape.toSet(),
        PieceCatalog.byKind(PieceKind.t4E).shape.toSet(),
        PieceCatalog.byKind(PieceKind.t4S).shape.toSet(),
        PieceCatalog.byKind(PieceKind.t4W).shape.toSet(),
      ];
      for (var i = 0; i < shapes.length; i++) {
        for (var j = i + 1; j < shapes.length; j++) {
          expect(shapes[i], isNot(shapes[j]));
        }
      }
    });
  });
}
