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
    'exports paper mesh previews from the actual PrinterStage painter',
    (tester) async {
      tester.view.physicalSize = const ui.Size(1536, 1536);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final archive = await tester.runAsync(
        () => RuntimeAssetArchive.load(),
      );
      if (archive == null) {
        throw StateError('Runtime paper asset archive failed to load.');
      }
      final images = await tester.runAsync(
        () => PrinterStageImages.load(archive),
      );
      if (images == null) {
        throw StateError('PrinterStage paper layers failed to decode.');
      }
      addTearDown(images.dispose);

      const size = 1536.0;
      final boundaryKey = GlobalKey();
      final output = Directory('build/paper-grid-preview');
      final directoryReady = await tester.runAsync(
        () => output.create(recursive: true),
      );
      if (directoryReady == null) {
        throw StateError('Paper preview output directory was not created.');
      }

      Future<Uint8List> capture({
        double feedOffsetY = 0,
        bool showGrid = false,
      }) async {
        final frame = PrinterStageFrame(
          crossbarRect: PrinterStageGeometry.crossbarRect,
          leftSliderRect: PrinterStageGeometry.leftSliderRect,
          rightSliderRect: PrinterStageGeometry.rightSliderRect,
          printHeadRect: PrinterStageGeometry.printHeadRect,
          paperFeedOffsetY: feedOffsetY,
          showPaperGrid: showGrid,
        );
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: SizedBox(
                  width: size,
                  height: size,
                  child: PrinterStage(images: images, frame: frame),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(boundaryKey),
        );
        final bytes = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          try {
            final data = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (data == null) {
              throw StateError('PrinterStage PNG encoding failed.');
            }
            return Uint8List.fromList(
              data.buffer.asUint8List(
                data.offsetInBytes,
                data.lengthInBytes,
              ),
            );
          } finally {
            image.dispose();
          }
        });
        if (bytes == null) {
          throw StateError('PrinterStage capture returned no PNG bytes.');
        }
        return bytes;
      }

      Future<void> save(String name, Uint8List bytes) async {
        final saved = await tester.runAsync(
          () => File('${output.path}/$name').writeAsBytes(
            bytes,
            flush: true,
          ),
        );
        if (saved == null) {
          throw StateError('Could not save paper preview: $name');
        }
      }

      Future<Uint8List> crop(
        Uint8List sourceBytes,
        ui.Rect sourceRect,
        int width,
        int height,
      ) async {
        final result = await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(sourceBytes);
          final frame = await codec.getNextFrame();
          try {
            final recorder = ui.PictureRecorder();
            final canvas = ui.Canvas(recorder);
            canvas.drawImageRect(
              frame.image,
              sourceRect,
              ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
              ui.Paint()..filterQuality = ui.FilterQuality.high,
            );
            final picture = recorder.endRecording();
            try {
              final image = await picture.toImage(width, height);
              try {
                final data = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                if (data == null) {
                  throw StateError('Paper crop PNG encoding failed.');
                }
                return Uint8List.fromList(
                  data.buffer.asUint8List(
                    data.offsetInBytes,
                    data.lengthInBytes,
                  ),
                );
              } finally {
                image.dispose();
              }
            } finally {
              picture.dispose();
            }
          } finally {
            frame.image.dispose();
            codec.dispose();
          }
        });
        if (result == null) {
          throw StateError('Paper crop returned no PNG bytes.');
        }
        return result;
      }

      final idle = await capture();
      await save('task1-idle-composite.png', idle);

      final overlay = await capture(showGrid: true);
      await save('task1-grid-overlay.png', overlay);

      const feedOffsets = <double>[
        160,
        320,
        520,
        720,
        960,
        1120,
        1280,
        1480,
      ];
      final feedPngs = <double, Uint8List>{};
      for (final offset in feedOffsets) {
        final bytes = await capture(feedOffsetY: offset);
        feedPngs[offset] = bytes;
        final suffix = offset.abs().round().toString().padLeft(4, '0');
        await save('task1-feed-$suffix.png', bytes);
      }

      await save(
        'task1-curl-transition-idle-crop.png',
        await crop(
          idle,
          const ui.Rect.fromLTWH(0, 1060, 1536, 476),
          1536,
          476,
        ),
      );
      await save(
        'task1-feed-continuous-mesh-crop.png',
        await crop(
          feedPngs[320]!,
          const ui.Rect.fromLTWH(0, 780, 1536, 430),
          1536,
          430,
        ),
      );
      await save(
        'task1-under-roller-occlusion-crop.png',
        await crop(
          feedPngs[960]!,
          const ui.Rect.fromLTWH(0, 1000, 1536, 536),
          1536,
          560,
        ),
      );
      await save(
        'task1-paper-hidden-behind-lower-body.png',
        feedPngs[1480]!,
      );

      final readmeSaved = await tester.runAsync(
        () => File('${output.path}/README.txt').writeAsString(
          'Task 1 Tahap 1 — actual PrinterStage Canvas 2D captures\n'
          'All PNG files were captured from the application PrinterStage painter.\n'
          'The mesh keeps the measured 15x11 grid and adds hidden continuations under '
          'the upper roller and lower housing: 17x11 vertices, 160 cells, '
          '960 triangle indices.\n'
          'Feed snapshots use positive Y offsets so the same connected sheet follows '
          'the curl/underside path and is progressively hidden by the lower body.\n'
          'No Run #53 artwork, print animation, APK, or device-eval is included.\n',
          flush: true,
        ),
      );
      if (readmeSaved == null) {
        throw StateError('Could not write the paper preview README.');
      }

      expect(
        File('${output.path}/task1-idle-composite.png').lengthSync(),
        greaterThan(1000),
      );
      expect(
        File('${output.path}/task1-grid-overlay.png').lengthSync(),
        greaterThan(1000),
      );
      expect(
        File('${output.path}/task1-feed-1480.png').lengthSync(),
        greaterThan(1000),
      );
      expect(feedPngs, hasLength(feedOffsets.length));
    },
  );
}
