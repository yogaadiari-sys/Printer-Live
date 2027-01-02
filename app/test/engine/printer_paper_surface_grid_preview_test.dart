import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_paper_surface_grid.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'exports Task 1 grid overlay and curl crop from runtime background',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final background = await archive.decodeImage(
        'background/PFP_Printer_Static_Background_With_Paper.png',
      );
      try {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        canvas.drawImageRect(
          background,
          ui.Rect.fromLTWH(
            0,
            0,
            background.width.toDouble(),
            background.height.toDouble(),
          ),
          const ui.Rect.fromLTWH(0, 0, 1536, 1536),
          ui.Paint()..filterQuality = ui.FilterQuality.high,
        );
        PrinterPaperSurfaceGrid.paintDiagnosticGrid(canvas);

        final picture = recorder.endRecording();
        try {
          final full = await picture.toImage(1536, 1536);
          try {
            final data = await full.toByteData(format: ui.ImageByteFormat.png);
            if (data == null) {
              throw StateError('Grid overlay PNG encoding failed.');
            }
            final bytes = Uint8List.fromList(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            );
            final output = Directory('build/paper-grid-preview');
            await output.create(recursive: true);
            await File('build/paper-grid-preview/task1-grid-overlay.png')
                .writeAsBytes(bytes, flush: true);

            final cropRecorder = ui.PictureRecorder();
            final cropCanvas = ui.Canvas(cropRecorder);
            cropCanvas.drawImageRect(
              full,
              const ui.Rect.fromLTWH(0, 1030, 1536, 500),
              const ui.Rect.fromLTWH(0, 0, 1536, 500),
              ui.Paint()..filterQuality = ui.FilterQuality.high,
            );
            final cropPicture = cropRecorder.endRecording();
            try {
              final crop = await cropPicture.toImage(1536, 500);
              try {
                final cropData = await crop.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                if (cropData == null) {
                  throw StateError('Curl detail PNG encoding failed.');
                }
                await File('build/paper-grid-preview/task1-curl-detail.png')
                    .writeAsBytes(
                      cropData.buffer.asUint8List(
                        cropData.offsetInBytes,
                        cropData.lengthInBytes,
                      ),
                      flush: true,
                    );
              } finally {
                crop.dispose();
              }
            } finally {
              cropPicture.dispose();
            }
          } finally {
            full.dispose();
          }
        } finally {
          picture.dispose();
        }

        expect(
          File('build/paper-grid-preview/task1-grid-overlay.png').lengthSync(),
          greaterThan(1000),
        );
        expect(
          File('build/paper-grid-preview/task1-curl-detail.png').lengthSync(),
          greaterThan(1000),
        );
      } finally {
        background.dispose();
      }
    },
  );
}
