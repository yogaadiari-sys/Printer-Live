import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer/pfp_printer.dart' show GiftTier;
import 'package:pfp_printer_app/engine/print_timeline.dart';
import 'package:pfp_printer_app/engine/printer_artwork_composer.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/printer_task1_motion.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';
import 'package:pfp_printer_app/engine/synthetic_print_job.dart';

import 'test_font_loader.dart';

class _PaperGridPreviewPainter extends CustomPainter {
  const _PaperGridPreviewPainter(this.images);

  final PrinterStageImages images;

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    const bounds = ui.Rect.fromLTWH(0, 0, 1536, 1536);
    canvas.save();
    canvas.scale(size.width / 1536, size.height / 1536);
    canvas.drawImageRect(
      images.background,
      bounds,
      bounds,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
    final paper = images.blankPaper;
    if (paper == null) {
      throw StateError('Paper grid preview requires the isolated paper layer.');
    }
    canvas.drawImageRect(
      paper,
      bounds,
      bounds,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
    final curlLip = images.curlLip;
    if (curlLip != null) {
      canvas.drawImageRect(
        curlLip,
        bounds,
        bounds,
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
    }
    canvas.save();
    canvas.clipPath(PrinterPaperSurface.pagePath);
    canvas.drawPath(
      PrinterPaperSurface.calibrationGridPath,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const ui.Color(0xC04CC7DE)
        ..isAntiAlias = true,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PaperGridPreviewPainter oldDelegate) =>
      !identical(images, oldDelegate.images);
}

Future<Uint8List> _capturePaperGrid(
  WidgetTester tester, {
  required PrinterStageImages images,
}) async {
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
            child: CustomPaint(
              size: const Size(1536, 1536),
              painter: _PaperGridPreviewPainter(images),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();

  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw StateError('Paper grid preview could not be encoded.');
      }
      return Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  });
  if (bytes == null) {
    throw StateError('Paper grid preview capture did not complete.');
  }
  return bytes;
}

Future<Uint8List> _avatarFixture() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    const ui.Rect.fromLTWH(0, 0, 512, 512),
    ui.Paint()
      ..shader = ui.Gradient.linear(
        const ui.Offset(0, 0),
        const ui.Offset(512, 512),
        const [ui.Color(0xFFDDEBF3), ui.Color(0xFF8BAFC5)],
      ),
  );
  canvas.drawOval(
    const ui.Rect.fromLTWH(74, 292, 364, 260),
    ui.Paint()..color = const ui.Color(0xFF244F69),
  );
  canvas.drawCircle(
    const ui.Offset(256, 205),
    112,
    ui.Paint()..color = const ui.Color(0xFFCE956F),
  );
  final hair = ui.Path()
    ..moveTo(145, 202)
    ..cubicTo(128, 78, 374, 58, 370, 207)
    ..cubicTo(334, 150, 295, 137, 252, 148)
    ..cubicTo(214, 148, 176, 165, 145, 202)
    ..close();
  canvas.drawPath(hair, ui.Paint()..color = const ui.Color(0xFF263C48));
  canvas.drawOval(
    const ui.Rect.fromLTWH(195, 216, 25, 12),
    ui.Paint()..color = const ui.Color(0xFF263C48),
  );
  canvas.drawOval(
    const ui.Rect.fromLTWH(292, 216, 25, 12),
    ui.Paint()..color = const ui.Color(0xFF263C48),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(512, 512);
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('Avatar fixture could not be encoded.');
    return Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  } finally {
    image.dispose();
  }
}

Future<ui.Image> _prepareMovingSheet({
  required ui.Image blankPaper,
  required ui.Image artwork,
}) async {
  const bounds = ui.Rect.fromLTWH(0, 0, 1536, 1536);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawImageRect(
    blankPaper,
    bounds,
    bounds,
    ui.Paint()..filterQuality = ui.FilterQuality.high,
  );
  canvas.drawImageRect(
    artwork,
    bounds,
    bounds,
    ui.Paint()..filterQuality = ui.FilterQuality.high,
  );
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(1536, 1536);
  } finally {
    picture.dispose();
  }
}

Future<Uint8List> _captureScene(
  WidgetTester tester, {
  required PrinterStageImages images,
  required PrinterStageFrame frame,
}) async {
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
            child: PrinterStage(images: images, frame: frame),
          ),
        ),
      ),
    ),
  );
  await tester.pump();

  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw StateError('Task 1 preview could not be encoded.');
      }
      return Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  });
  if (bytes == null) {
    throw StateError('Task 1 preview capture did not complete.');
  }
  return bytes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'exports calibrated paper grid and Task 1 curl progression previews',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late PrinterStageImages images;
      late ui.Image artwork;
      late ui.Image movingSheet;
      late PrinterStageFrame photoFrame;
      late PrinterStageFrame curlQuarterFrame;
      late PrinterStageFrame curlHalfFrame;
      late PrinterStageFrame curlFrame;
      late PrinterStageFrame curlEndFrame;

      await tester.runAsync(() async {
        await loadPrinterTestFonts();
        final archive = await RuntimeAssetArchive.load();
        images = await PrinterStageImages.load(archive);
        final avatar = await _avatarFixture();
        final composer = PrinterArtworkComposer(archive);
        const templatesByPhysicalSlot = <String>[
          '01_free_classic',
          '02_small_rose',
          '03_small_ribbon',
          '01_free_classic',
        ];
        const printOrder = <int>[3, 2, 1, 4];
        artwork = await composer.prepareFreeSmallSheet(
          sheetTemplateId: 'T1',
          cards: [
            for (var index = 0; index < templatesByPhysicalSlot.length; index++)
              PrinterCardArtworkInput(
                templateId: templatesByPhysicalSlot[index],
                avatarBytes: avatar,
                displayName: const ['Yoga', 'Dina', 'Rani', 'Bima'][index],
              ),
          ],
        );
        movingSheet = await _prepareMovingSheet(
          blankPaper: images.blankPaper!,
          artwork: artwork,
        );

        final plan = PrinterTask1MotionPlan.fromAssets(
          archive: archive,
          sheetTemplateId: 'T1',
          cardTemplatesByPhysicalSlot: templatesByPhysicalSlot,
          orderedSlots: printOrder,
        );

        final firstProfile = plan.profileFor(orderIndex: 0, isFinalCard: false);
        final firstSweep = firstProfile.segments.firstWhere(
          (segment) => segment.phase == PrinterMotionPhase.photoSweep,
        );
        final photoTime =
            firstSweep.start +
            Duration(microseconds: firstSweep.duration.inMicroseconds ~/ 2);
        final photoResolver = PrinterTask1FrameResolver(
          plan: plan,
          artwork: artwork,
          completedSlots: <int>{},
        );
        photoFrame = photoResolver(
          const SyntheticPrintJob(
            id: 'task1-photo-preview',
            kind: SyntheticPrintJobKind.gift,
            templateId: '03_small_ribbon',
            giftTier: GiftTier.small,
            slotNumber: 3,
            sheetTemplateId: 'T1',
          ),
          PrintTimeline(firstProfile).frameAt(photoTime),
        );

        final finalProfile = plan.profileFor(orderIndex: 3, isFinalCard: true);
        final feedSegment = finalProfile.segments.lastWhere(
          (segment) => segment.phase == PrinterMotionPhase.paperFeed,
        );
        final curlResolver = PrinterTask1FrameResolver(
          plan: plan,
          artwork: artwork,
          movingSheetLayer: movingSheet,
          completedSlots: <int>{3, 2, 1},
        );
        const curlJob = SyntheticPrintJob(
          id: 'task1-curl-preview',
          kind: SyntheticPrintJobKind.free,
          templateId: '01_free_classic',
          slotNumber: 4,
          previousSlotNumber: 1,
          sheetTemplateId: 'T1',
          isFinalCard: true,
        );
        final finalFeedTimeline = PrintTimeline(finalProfile);

        PrinterStageFrame frameAtFeedProgress(double progress) {
          final feedTime =
              feedSegment.start +
              Duration(
                microseconds:
                    (feedSegment.duration.inMicroseconds * progress).round(),
              );
          return curlResolver(
            curlJob,
            finalFeedTimeline.frameAt(feedTime),
          );
        }

        curlQuarterFrame = frameAtFeedProgress(0.25);
        curlHalfFrame = frameAtFeedProgress(0.50);
        curlFrame = frameAtFeedProgress(0.72);
        curlEndFrame = curlResolver(
          curlJob,
          finalFeedTimeline.frameAt(feedSegment.end),
        );
      });

      addTearDown(images.dispose);
      addTearDown(artwork.dispose);
      addTearDown(movingSheet.dispose);

      final paperGridPng = await _capturePaperGrid(tester, images: images);
      final photoPng = await _captureScene(
        tester,
        images: images,
        frame: photoFrame,
      );
      final curlQuarterPng = await _captureScene(
        tester,
        images: images,
        frame: curlQuarterFrame,
      );
      final curlHalfPng = await _captureScene(
        tester,
        images: images,
        frame: curlHalfFrame,
      );
      final curlPng = await _captureScene(
        tester,
        images: images,
        frame: curlFrame,
      );
      final curlEndPng = await _captureScene(
        tester,
        images: images,
        frame: curlEndFrame,
      );

      final outputDirectory = Directory('build/visual-previews/task1-motion');
      await tester.runAsync(() async {
        outputDirectory.createSync(recursive: true);
        await File(outputDirectory.path + '/task1-paper-grid.png')
            .writeAsBytes(paperGridPng, flush: true);
        await File(outputDirectory.path + '/task1-photo-sweep.png')
            .writeAsBytes(photoPng, flush: true);
        await File(outputDirectory.path + '/task1-paper-curl-25.png')
            .writeAsBytes(curlQuarterPng, flush: true);
        await File(outputDirectory.path + '/task1-paper-curl-50.png')
            .writeAsBytes(curlHalfPng, flush: true);
        await File(outputDirectory.path + '/task1-paper-curl.png')
            .writeAsBytes(curlPng, flush: true);
        await File(outputDirectory.path + '/task1-paper-curl-final.png')
            .writeAsBytes(curlEndPng, flush: true);
        await File(outputDirectory.path + '/README.txt').writeAsString(
          'PFP Printer — Task 1 geometry diagnostics\n' +
              'Calibrated paper grid: 10 columns x 14 rows.\n' +
              'Feed progression: 25%, 50%, 72%, and 100%.\n' +
              'Photo scan and synthetic Free/Small T1 sample data only.\n' +
              'Partial curl-lip occlusion is intentional.\n' +
              'All previews are full-scene 1536x1536 PNGs.\n',
          flush: true,
        );
      });

      for (final png in [
        paperGridPng,
        photoPng,
        curlQuarterPng,
        curlHalfPng,
        curlPng,
        curlEndPng,
      ]) {
        expect(png.length, greaterThan(1000));
      }
      for (final name in [
        'task1-paper-grid.png',
        'task1-photo-sweep.png',
        'task1-paper-curl-25.png',
        'task1-paper-curl-50.png',
        'task1-paper-curl.png',
        'task1-paper-curl-final.png',
      ]) {
        expect(
          File(outputDirectory.path + '/' + name).lengthSync(),
          greaterThan(1000),
        );
      }
    },
  );
}
