import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_paper_surface_geometry.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PrinterPaperSurfaceGeometry', () {
    test('retains every measured station from the supplied 1536 map', () {
      expect(
        PrinterPaperSurfaceGeometry.stations
            .map((station) => station.y)
            .toList(),
        [220, 500, 700, 900, 1100, 1220, 1300, 1436],
      );
      expect(
        PrinterPaperSurfaceGeometry.flatStationCount,
        6,
      );
    });

    test('interpolates between adjacent measured paper edges', () {
      expect(
        PrinterPaperSurfaceGeometry.leftEdgeAt(600),
        closeTo(198.5, 0.001),
      );
      expect(
        PrinterPaperSurfaceGeometry.rightEdgeAt(600),
        closeTo(1336.5, 0.001),
      );
      expect(
        PrinterPaperSurfaceGeometry.pointAt(u: 0.5, y: 500),
        const ui.Offset(767.5, 500),
      );
    });

    test('uses one stable material coordinate for paper and artwork', () {
      const source = ui.Offset(471.75, 700);
      final material =
          PrinterPaperSurfaceGeometry.materialCoordinatesOf(source);
      final paper = PrinterPaperSurfaceGeometry.mapMaterialPoint(
        material,
        feedDistance: 200,
      );
      final artwork = PrinterPaperSurfaceGeometry.mapMaterialPoint(
        material,
        feedDistance: 200,
      );

      expect(material.u, closeTo(0.25, 0.0001));
      expect(paper, const ui.Offset(449.25, 900));
      expect(artwork, paper);
    });

    test('keeps flat, transition and curl-face boundaries distinct', () {
      expect(
        PrinterPaperSurfaceGeometry.zoneAt(1219),
        PrinterPaperSurfaceZone.flat,
      );
      expect(
        PrinterPaperSurfaceGeometry.zoneAt(1220),
        PrinterPaperSurfaceZone.transition,
      );
      expect(
        PrinterPaperSurfaceGeometry.zoneAt(1299),
        PrinterPaperSurfaceZone.transition,
      );
      expect(
        PrinterPaperSurfaceGeometry.zoneAt(1300),
        PrinterPaperSurfaceZone.curlFace,
      );
      expect(
        PrinterPaperSurfaceGeometry.zoneAt(1436),
        PrinterPaperSurfaceZone.curlFace,
      );
    });

    test(
      'builds a mesh from exact stations without replacing control rows',
      () {
      final vertices =
          PrinterPaperSurfaceGeometry.buildStationGrid(columns: 4);

      expect(vertices.length, 8 * 5);
      expect(vertices.first, const ui.Offset(290, 220));
      expect(vertices[4], const ui.Offset(1246, 220));
      expect(vertices[5], const ui.Offset(221, 500));
      expect(vertices.last, const ui.Offset(1463, 1436));
    });

    test('rejects coordinates outside the measured geometry', () {
      expect(
        () => PrinterPaperSurfaceGeometry.pointAt(u: -0.01, y: 500),
        throwsRangeError,
      );
      expect(
        () => PrinterPaperSurfaceGeometry.pointAt(u: 0.5, y: 219),
        throwsRangeError,
      );
      expect(
        () => PrinterPaperSurfaceGeometry.buildStationGrid(columns: 0),
        throwsRangeError,
      );
    });
  });

  test(
    'exports the paper-surface control grid over the official background',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final background = await archive.decodeImage(
        'background/PFP_Printer_Static_Background_With_Paper.png',
      );
      try {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        canvas.drawImage(
          background,
          ui.Offset.zero,
          ui.Paint()..filterQuality = ui.FilterQuality.high,
        );
        PrinterPaperSurfaceGeometry.paintDiagnosticOverlay(canvas);

        final picture = recorder.endRecording();
        try {
          final image = await picture.toImage(1536, 1536);
          try {
            expect(image.width, 1536);
            expect(image.height, 1536);
            final data = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            expect(data, isNotNull);

            final outputDirectory =
                Directory('build/visual-previews/task1-geometry');
            outputDirectory.createSync(recursive: true);
            final outputFile = File(
              'build/visual-previews/task1-geometry/'
              'task1-paper-surface-grid.png',
            );
            await outputFile.writeAsBytes(
              data!.buffer.asUint8List(
                data.offsetInBytes,
                data.lengthInBytes,
              ),
              flush: true,
            );

            expect(outputFile.lengthSync(), greaterThan(1000));
          } finally {
            image.dispose();
          }
        } finally {
          picture.dispose();
        }
      } finally {
        background.dispose();
      }
    },
  );
}
