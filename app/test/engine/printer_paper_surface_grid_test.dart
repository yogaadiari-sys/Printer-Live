import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_paper_surface_grid.dart';

void main() {
  group('PrinterPaperSurfaceGrid', () {
    test('retains the measured grid topology', () {
      expect(PrinterPaperSurfaceGrid.rowCount, 15);
      expect(PrinterPaperSurfaceGrid.columnCount, 11);
      expect(PrinterPaperSurfaceGrid.points, hasLength(165));
      expect(PrinterPaperSurfaceGrid.cellCount, 140);
      expect(PrinterPaperSurfaceGrid.triangleIndices, hasLength(840));
    });

    test('retains measured perspective rows and lower curl', () {
      expect(PrinterPaperSurfaceGrid.rowY.first, 250.5);
      expect(PrinterPaperSurfaceGrid.rowY[9], 1091.5);
      expect(PrinterPaperSurfaceGrid.rowY.last, 1436.5);
      expect(PrinterPaperSurfaceGrid.rowX.first.first, closeTo(283.88, 0.01));
      expect(PrinterPaperSurfaceGrid.rowX.first.last, closeTo(1252.61, 0.01));
      expect(PrinterPaperSurfaceGrid.rowX.last.first, closeTo(74.62, 0.01));
      expect(PrinterPaperSurfaceGrid.rowX.last.last, closeTo(1460.51, 0.01));
    });

    test('every measured cell has consistent triangle winding', () {
      final points = PrinterPaperSurfaceGrid.points;
      final indices = PrinterPaperSurfaceGrid.triangleIndices;
      for (var offset = 0; offset < indices.length; offset += 3) {
        final a = points[indices[offset]];
        final b = points[indices[offset + 1]];
        final c = points[indices[offset + 2]];
        final cross =
            (b.dx - a.dx) * (c.dy - a.dy) - (b.dy - a.dy) * (c.dx - a.dx);
        expect(cross, greaterThan(0));
      }
    });

    test('material lookup returns exact measured corners', () {
      expect(
        PrinterPaperSurfaceGrid.pointAt(u: 0, v: 0),
        const ui.Offset(283.88, 250.5),
      );
      expect(
        PrinterPaperSurfaceGrid.pointAt(u: 1, v: 1),
        const ui.Offset(1460.51, 1436.5),
      );
      expect(
        PrinterPaperSurfaceGrid.pointAt(u: 0.5, v: 0),
        const ui.Offset(768.5, 250.5),
      );
    });

    test('material lookup rejects coordinates outside the sheet', () {
      expect(
        () => PrinterPaperSurfaceGrid.pointAt(u: -0.01, v: 0.5),
        throwsRangeError,
      );
      expect(
        () => PrinterPaperSurfaceGrid.pointAt(u: 0.5, v: 1.01),
        throwsRangeError,
      );
    });

    test('feed distance uses the measured transition and curl span', () {
      expect(PrinterPaperSurfaceGrid.feedOffsetPixels(0), 0);
      expect(
        PrinterPaperSurfaceGrid.feedOffsetPixels(1),
        PrinterPaperSurfaceGrid.rowY.last -
            PrinterPaperSurfaceGrid.rowY[10],
      );
      expect(
        () => PrinterPaperSurfaceGrid.feedOffsetPixels(-0.01),
        throwsRangeError,
      );
      expect(
        () => PrinterPaperSurfaceGrid.feedOffsetPixels(1.01),
        throwsRangeError,
      );
      expect(PrinterPaperSurfaceGrid.surfaceVerticesForFeed(0), isNotNull);
      expect(PrinterPaperSurfaceGrid.surfaceVerticesForFeed(1), isNotNull);
    });

    test(
      'material mesh separates local coordinates from screen projection',
      () {
        final mesh = PrinterPaperSurfaceGrid.materialMesh;
        expect(mesh.materialPositions, hasLength(165));
        expect(mesh.sourceTextureCoordinates, PrinterPaperSurfaceGrid.points);
        expect(mesh.surfacePositions, PrinterPaperSurfaceGrid.points);
        expect(mesh.surfaceTextureCoordinates, mesh.materialPositions);
        expect(mesh.indices, hasLength(840));
        expect(mesh.materialPositions.first, const ui.Offset(0, 0));
        expect(mesh.materialPositions.last, const ui.Offset(1535, 1186));
      },
    );

    test('screen-to-material inverse maps measured grid nodes exactly', () {
      for (
        var index = 0;
        index < PrinterPaperSurfaceGrid.points.length;
        index++
      ) {
        final actual = PrinterPaperSurfaceGrid.materialCoordinateAtScreenPoint(
          PrinterPaperSurfaceGrid.points[index],
        );
        final expected = PrinterPaperSurfaceGrid.materialPositions[index];
        expect(actual.dx, closeTo(expected.dx, 0.001));
        expect(actual.dy, closeTo(expected.dy, 0.001));
      }
    });

    test(
      'screen-to-material inverse preserves points inside measured cells',
      () {
        const row = 7;
        const column = 4;
        final a = PrinterPaperSurfaceGrid
            .points[row * PrinterPaperSurfaceGrid.columnCount + column];
        final b = PrinterPaperSurfaceGrid
            .points[row * PrinterPaperSurfaceGrid.columnCount + column + 1];
        final c = PrinterPaperSurfaceGrid
            .points[(row + 1) * PrinterPaperSurfaceGrid.columnCount + column];
        final sample = ui.Offset(
          a.dx * 0.2 + b.dx * 0.3 + c.dx * 0.5,
          a.dy * 0.2 + b.dy * 0.3 + c.dy * 0.5,
        );
        final material =
            PrinterPaperSurfaceGrid.materialCoordinateAtScreenPoint(sample);
        final expected = ui.Offset(
          PrinterPaperSurfaceGrid
                      .materialPositions[row *
                              PrinterPaperSurfaceGrid.columnCount +
                          column]
                      .dx *
                  0.2 +
              PrinterPaperSurfaceGrid
                      .materialPositions[row *
                              PrinterPaperSurfaceGrid.columnCount +
                          column +
                          1]
                      .dx *
                  0.3 +
              PrinterPaperSurfaceGrid
                      .materialPositions[(row + 1) *
                              PrinterPaperSurfaceGrid.columnCount +
                          column]
                      .dx *
                  0.5,
          PrinterPaperSurfaceGrid
                      .materialPositions[row *
                              PrinterPaperSurfaceGrid.columnCount +
                          column]
                      .dy *
                  0.2 +
              PrinterPaperSurfaceGrid
                      .materialPositions[row *
                              PrinterPaperSurfaceGrid.columnCount +
                          column +
                          1]
                      .dy *
                  0.3 +
              PrinterPaperSurfaceGrid
                      .materialPositions[(row + 1) *
                              PrinterPaperSurfaceGrid.columnCount +
                          column]
                      .dy *
                  0.5,
        );
        expect(material.dx, closeTo(expected.dx, 0.001));
        expect(material.dy, closeTo(expected.dy, 0.001));
      },
    );
  });
}
