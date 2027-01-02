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
      expect(
        PrinterPaperSurfaceGrid.rowX.first.first,
        closeTo(283.88, 0.01),
      );
      expect(
        PrinterPaperSurfaceGrid.rowX.first.last,
        closeTo(1252.61, 0.01),
      );
      expect(
        PrinterPaperSurfaceGrid.rowX.last.first,
        closeTo(74.62, 0.01),
      );
      expect(
        PrinterPaperSurfaceGrid.rowX.last.last,
        closeTo(1460.51, 0.01),
      );
    });

    test('every measured cell has consistent triangle winding', () {
      final points = PrinterPaperSurfaceGrid.points;
      final indices = PrinterPaperSurfaceGrid.triangleIndices;
      for (var offset = 0; offset < indices.length; offset += 3) {
        final a = points[indices[offset]];
        final b = points[indices[offset + 1]];
        final c = points[indices[offset + 2]];
        final cross =
            (b.dx - a.dx) * (c.dy - a.dy) -
            (b.dy - a.dy) * (c.dx - a.dx);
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

    test('mesh supports feed translation without changing topology', () {
      expect(
        PrinterPaperSurfaceGrid.buildVertices(),
        isA<ui.Vertices>(),
      );
      expect(
        PrinterPaperSurfaceGrid.buildVertices(feedOffsetY: 24),
        isA<ui.Vertices>(),
      );
      expect(
        () => PrinterPaperSurfaceGrid.buildVertices(feedOffsetY: double.nan),
        throwsArgumentError,
      );
    });
  });
}
