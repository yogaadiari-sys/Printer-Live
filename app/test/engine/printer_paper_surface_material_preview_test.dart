import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

Future<Uint8List> _encodePng(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  if (data == null) throw StateError('PNG encoding failed.');
  return Uint8List.fromList(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'exports paper material through the production Canvas painter',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final images = await PrinterStageImages.load(archive);
      try {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        const frame = PrinterStageFrame.standby(
          showPaperSurfaceDiagnosticGrid: true,
        );
        // Use the exact same CustomPainter class as PrinterStage, but paint
        // directly into a PictureRecorder to avoid the widget-test fake clock,
        // pump cycle, and RenderRepaintBoundary.toImage path.
        PrinterStagePainter(
          images,
          frame,
        ).paint(canvas, const ui.Size(1536, 1536));

        final picture = recorder.endRecording();
        try {
          final full = await picture.toImage(1536, 1536);
          try {
            final fullBytes = await _encodePng(full);
            final materialTexture = images.paperMaterialTexture;
            if (materialTexture == null) {
              throw StateError(
                'The runtime paper material texture was not loaded.',
              );
            }
            final materialBytes = await _encodePng(materialTexture);

            final cropRecorder = ui.PictureRecorder();
            final cropCanvas = ui.Canvas(cropRecorder);
            cropCanvas.drawImageRect(
              full,
              const ui.Rect.fromLTWH(0, 1000, 1536, 536),
              const ui.Rect.fromLTWH(0, 0, 1536, 536),
              ui.Paint()..filterQuality = ui.FilterQuality.high,
            );
            final cropPicture = cropRecorder.endRecording();
            late Uint8List cropBytes;
            try {
              final crop = await cropPicture.toImage(1536, 536);
              try {
                cropBytes = await _encodePng(crop);
              } finally {
                crop.dispose();
              }
            } finally {
              cropPicture.dispose();
            }

            final output = Directory('build/paper-grid-preview/approach-c')
              ..createSync(recursive: true);
            await File('${output.path}/paper-surface-idle-grid.png')
                .writeAsBytes(fullBytes, flush: true);
            await File('${output.path}/paper-material-unwrapped.png')
                .writeAsBytes(materialBytes, flush: true);
            await File('${output.path}/paper-surface-curl-detail.png')
                .writeAsBytes(cropBytes, flush: true);
            await File('${output.path}/README.txt').writeAsString(
              'Approach C — paper-surface-first\n'
              'paper-surface-idle-grid.png is painted by the production PrinterStagePainter.\n'
              'paper-material-unwrapped.png is the once-generated paper-local texture.\n'
              'paper-surface-curl-detail.png is cropped from the same painter output.\n'
              'No card artwork is present in this Stage 1 diagnostic.\n',
              flush: true,
            );

            expect(
              File('${output.path}/paper-surface-idle-grid.png').lengthSync(),
              greaterThan(1000),
            );
            expect(
              File('${output.path}/paper-material-unwrapped.png').lengthSync(),
              greaterThan(1000),
            );
            expect(
              File('${output.path}/paper-surface-curl-detail.png').lengthSync(),
              greaterThan(1000),
            );
          } finally {
            full.dispose();
          }
        } finally {
          picture.dispose();
        }
      } finally {
        images.dispose();
      }
    },
  );
}
