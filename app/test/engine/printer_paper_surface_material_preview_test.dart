import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_paper_surface_grid.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

Future<Uint8List> _encodePng(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  if (data == null) throw StateError('PNG encoding failed.');
  return Uint8List.fromList(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
}

Future<Uint8List> _readRgba(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (data == null) throw StateError('Could not read PNG pixels.');
  return Uint8List.fromList(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
}

Future<ui.Image> _paintProductionStage(
  PrinterStageImages images, {
  required bool showGrid,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final frame = PrinterStageFrame.standby(
    showPaperSurfaceDiagnosticGrid: showGrid,
  );
  PrinterStagePainter(images, frame).paint(canvas, const ui.Size(1536, 1536));
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(1536, 1536);
  } finally {
    picture.dispose();
  }
}

Future<Uint8List> _paperMaskPixels() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawPath(
    PrinterPaperSurfaceGrid.boundaryPath,
    ui.Paint()
      ..color = const ui.Color(0xffffffff)
      ..style = ui.PaintingStyle.fill
      ..isAntiAlias = true,
  );
  final picture = recorder.endRecording();
  try {
    final mask = await picture.toImage(1536, 1536);
    try {
      return await _readRgba(mask);
    } finally {
      mask.dispose();
    }
  } finally {
    picture.dispose();
  }
}

class _PixelMetrics {
  const _PixelMetrics({
    required this.samples,
    required this.meanAbsoluteError,
    required this.p95,
    required this.p99,
    required this.maximum,
  });

  final int samples;
  final double meanAbsoluteError;
  final int p95;
  final int p99;
  final int maximum;

  @override
  String toString() =>
      'samples=$samples\n'
      'mean_absolute_rgb_error=$meanAbsoluteError\n'
      'p95_absolute_rgb_error=$p95\n'
      'p99_absolute_rgb_error=$p99\n'
      'maximum_absolute_rgb_error=$maximum\n';
}

int _histogramPercentile(Uint32List histogram, int sampleCount, double p) {
  final target = (sampleCount * p).ceil();
  var cumulative = 0;
  for (var value = 0; value < histogram.length; value++) {
    cumulative += histogram[value];
    if (cumulative >= target) return value;
  }
  return histogram.length - 1;
}

_PixelMetrics _measurePaperDifference(
  Uint8List reconstructed,
  Uint8List reference,
  Uint8List mask,
) {
  const width = 1536;
  const height = 1536;
  final histogram = Uint32List(256);
  var sampleCount = 0;
  var totalError = 0;
  var maximum = 0;
  for (var y = 350; y < height; y++) {
    for (var x = 100; x < width - 100; x++) {
      final offset = (y * width + x) * 4;
      if (mask[offset + 3] < 250) continue;
      for (var channel = 0; channel < 3; channel++) {
        final difference =
            (reconstructed[offset + channel] - reference[offset + channel])
                .abs();
        histogram[difference]++;
        sampleCount++;
        totalError += difference;
        if (difference > maximum) maximum = difference;
      }
    }
  }
  if (sampleCount == 0) throw StateError('Paper comparison mask is empty.');
  return _PixelMetrics(
    samples: sampleCount,
    meanAbsoluteError: totalError / sampleCount,
    p95: _histogramPercentile(histogram, sampleCount, 0.95),
    p99: _histogramPercentile(histogram, sampleCount, 0.99),
    maximum: maximum,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reconstructs idle paper from separate base and illumination maps',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final images = await PrinterStageImages.load(archive);
      ui.Image? idle;
      ui.Image? grid;
      try {
        expect(images.background.width, 1536);
        expect(images.background.height, 1536);
        final base = images.paperBaseTexture;
        final illumination = images.paperIlluminationTexture;
        expect(base, isNotNull);
        expect(illumination, isNotNull);
        final baseTexture = base!;
        final illuminationTexture = illumination!;
        expect(baseTexture.width, 1536);
        expect(
          baseTexture.height,
          PrinterPaperSurfaceGrid.materialHeight,
        );
        expect(illuminationTexture.width, 1536);
        expect(
          illuminationTexture.height,
          PrinterPaperSurfaceGrid.materialHeight,
        );
        expect(baseTexture, isNot(same(illuminationTexture)));

        // Both exports call the production PrinterStagePainter directly via
        // Canvas(PictureRecorder), not a widget scheduler or repaint boundary.
        final idleImage = await _paintProductionStage(
          images,
          showGrid: false,
        );
        idle = idleImage;
        final gridImage = await _paintProductionStage(
          images,
          showGrid: true,
        );
        grid = gridImage;
        final metrics = _measurePaperDifference(
          await _readRgba(idleImage),
          await _readRgba(images.background),
          await _paperMaskPixels(),
        );

        final output = Directory('build/paper-grid-preview/approach-c')
          ..createSync(recursive: true);
        await File('${output.path}/paper-surface-idle-reconstruction.png')
            .writeAsBytes(await _encodePng(idleImage), flush: true);
        await File('${output.path}/paper-surface-idle-grid.png')
            .writeAsBytes(await _encodePng(gridImage), flush: true);
        await File('${output.path}/paper-material-base.png')
            .writeAsBytes(await _encodePng(baseTexture), flush: true);
        await File('${output.path}/paper-material-illumination.png')
            .writeAsBytes(await _encodePng(illuminationTexture), flush: true);
        final cropRecorder = ui.PictureRecorder();
        final cropCanvas = ui.Canvas(cropRecorder);
        cropCanvas.drawImageRect(
          idleImage,
          const ui.Rect.fromLTWH(0, 1000, 1536, 536),
          const ui.Rect.fromLTWH(0, 0, 1536, 536),
          ui.Paint()..filterQuality = ui.FilterQuality.high,
        );
        final cropPicture = cropRecorder.endRecording();
        try {
          final crop = await cropPicture.toImage(1536, 536);
          try {
            await File('${output.path}/paper-surface-curl-detail.png')
                .writeAsBytes(await _encodePng(crop), flush: true);
          } finally {
            crop.dispose();
          }
        } finally {
          cropPicture.dispose();
        }
        await File('${output.path}/paper-surface-idle-metrics.txt')
            .writeAsString(metrics.toString(), flush: true);
        await File('${output.path}/README.txt').writeAsString(
          'Approach C — paper-surface-first\n'
          'All preview images are rendered by the production PrinterStagePainter.\n'
          'The base map retains fine paper detail after normalization against a\n'
          '5 px Gaussian low-frequency map. The illumination map carries the\n'
          'low-frequency colour and baked photograph shading.\n'
          'The encoding midpoint [220, 210, 190] is storage headroom only, not\n'
          'a physically inferred albedo. A per-channel layer gain reconstructs\n'
          'the idle appearance from the two maps through the same paper mesh.\n'
          'The original official background asset is not modified.\n'
          'No card artwork, feed animation, synthetic clean plate or APK is used.\n'
          'The pixel report compares the no-grid production painter against the\n'
          'official background inside the rasterized paper mask, below y=350\n'
          'and away from the side boundary.\n',
          flush: true,
        );

        expect(metrics.samples, greaterThan(1000000));
        expect(metrics.meanAbsoluteError, lessThan(1.5));
        expect(metrics.p95, lessThanOrEqualTo(4));
        expect(metrics.p99, lessThanOrEqualTo(8));
        expect(metrics.maximum, lessThanOrEqualTo(32));
        for (final name in [
          'paper-surface-idle-reconstruction.png',
          'paper-surface-idle-grid.png',
          'paper-material-base.png',
          'paper-material-illumination.png',
          'paper-surface-curl-detail.png',
          'paper-surface-idle-metrics.txt',
        ]) {
          expect(File('${output.path}/$name').lengthSync(), greaterThan(1000));
        }
      } finally {
        idle?.dispose();
        grid?.dispose();
        images.dispose();
      }
    },
  );
}
