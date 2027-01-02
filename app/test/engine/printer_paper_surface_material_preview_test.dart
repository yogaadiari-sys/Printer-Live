import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'exports paper material and idle mesh through the runtime Canvas painter',
    (tester) async {
      tester.view.physicalSize = const Size(1536, 1536);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late PrinterStageImages images;
      await tester.runAsync(() async {
        final archive = await RuntimeAssetArchive.load();
        images = await PrinterStageImages.load(archive);
      });
      addTearDown(images.dispose);

      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 1536,
                height: 1536,
                child: PrinterStage(
                  images: images,
                  frame: const PrinterStageFrame.standby(
                    showPaperSurfaceDiagnosticGrid: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      final output = Directory('build/paper-grid-preview/approach-c');
      output.createSync(recursive: true);

      final materialTexture = images.paperMaterialTexture;
      if (materialTexture == null) {
        throw StateError('The runtime paper material texture was not loaded.');
      }

      final captures = await tester.runAsync(() async {
        final full = await boundary.toImage(pixelRatio: 1);
        try {
          final fullData = await full.toByteData(format: ui.ImageByteFormat.png);
          final materialData = await materialTexture.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (fullData == null || materialData == null) {
            throw StateError('Paper-surface preview PNG encoding failed.');
          }
          final fullBytes = Uint8List.fromList(
            fullData.buffer.asUint8List(
              fullData.offsetInBytes,
              fullData.lengthInBytes,
            ),
          );
          final materialBytes = Uint8List.fromList(
            materialData.buffer.asUint8List(
              materialData.offsetInBytes,
              materialData.lengthInBytes,
            ),
          );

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
              final cropData = await crop.toByteData(
                format: ui.ImageByteFormat.png,
              );
              if (cropData == null) {
                throw StateError('Curl detail PNG encoding failed.');
              }
              cropBytes = Uint8List.fromList(
                cropData.buffer.asUint8List(
                  cropData.offsetInBytes,
                  cropData.lengthInBytes,
                ),
              );
            } finally {
              crop.dispose();
            }
          } finally {
            cropPicture.dispose();
          }

          return (
            full: fullBytes,
            material: materialBytes,
            crop: cropBytes,
          );
        } finally {
          full.dispose();
        }
      });
      if (captures == null) {
        throw StateError('Paper-surface export returned null.');
      }

      await File(output.path + '/paper-surface-idle-grid.png')
          .writeAsBytes(captures.full, flush: true);
      await File(output.path + '/paper-material-unwrapped.png')
          .writeAsBytes(captures.material, flush: true);
      await File(output.path + '/paper-surface-curl-detail.png')
          .writeAsBytes(captures.crop, flush: true);
      await File(output.path + '/README.txt').writeAsString(
        'Approach C — paper-surface-first\n'
        'paper-surface-idle-grid.png is rendered by PrinterStage, the runtime Canvas painter.\n'
        'paper-material-unwrapped.png is the once-generated paper-local texture.\n'
        'paper-surface-curl-detail.png is a crop from the same runtime painter output.\n'
        'No card artwork is present in this Stage 1 diagnostic.\n',
        flush: true,
      );

      expect(
        File(output.path + '/paper-surface-idle-grid.png').lengthSync(),
        greaterThan(1000),
      );
      expect(
        File(output.path + '/paper-material-unwrapped.png').lengthSync(),
        greaterThan(1000),
      );
      expect(
        File(output.path + '/paper-surface-curl-detail.png').lengthSync(),
        greaterThan(1000),
      );
    },
  );
}
