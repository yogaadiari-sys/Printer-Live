import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_paper_surface_grid.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

const _width = 1536;
const _height = 1536;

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

Float64List _identityTransform() => Float64List.fromList(const <double>[
  1,
  0,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  0,
  1,
]);

Future<ui.Image> _paintProductionStage(
  PrinterStageImages images, {
  required PrinterPaperSurfaceDiagnosticMode mode,
  ui.Shader? diagnosticShader,
  bool showGrid = false,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final frame = PrinterStageFrame.standby(
    showPaperSurfaceDiagnosticGrid: showGrid,
    paperSurfaceDiagnosticMode: mode,
    paperSurfaceDiagnosticShader: diagnosticShader,
  );
  PrinterStagePainter(images, frame).paint(canvas, const ui.Size(1536, 1536));
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(_width, _height);
  } finally {
    picture.dispose();
  }
}

Future<ui.Image> _makePaperMask() async {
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
    return await picture.toImage(_width, _height);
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
    required this.maximumX,
    required this.maximumY,
    required this.maximumChannel,
  });

  final int samples;
  final double meanAbsoluteError;
  final int p95;
  final int p99;
  final int maximum;
  final int maximumX;
  final int maximumY;
  final int maximumChannel;

  @override
  String toString() =>
      'samples=$samples\n'
      'mae_rgb=$meanAbsoluteError\n'
      'p95_rgb=$p95\n'
      'p99_rgb=$p99\n'
      'max_rgb=$maximum\n'
      'max_at_x=$maximumX\n'
      'max_at_y=$maximumY\n'
      'max_channel=$maximumChannel\n';
}

int _percentile(Uint32List histogram, int sampleCount, double fraction) {
  final target = (sampleCount * fraction).ceil();
  var cumulative = 0;
  for (var value = 0; value < histogram.length; value++) {
    cumulative += histogram[value];
    if (cumulative >= target) return value;
  }
  return histogram.length - 1;
}

_PixelMetrics _measure(
  Uint8List rendered,
  Uint8List reference,
  Uint8List mask, {
  required int firstY,
  required int endY,
}) {
  final histogram = Uint32List(256);
  var samples = 0;
  var total = 0;
  var maximum = 0;
  var maximumX = 0;
  var maximumY = 0;
  var maximumChannel = 0;
  for (var y = firstY; y < endY; y++) {
    for (var x = 100; x < _width - 100; x++) {
      final offset = (y * _width + x) * 4;
      if (mask[offset + 3] < 250) continue;
      for (var channel = 0; channel < 3; channel++) {
        final difference =
            (rendered[offset + channel] - reference[offset + channel]).abs();
        histogram[difference]++;
        samples++;
        total += difference;
        if (difference > maximum) {
          maximum = difference;
          maximumX = x;
          maximumY = y;
          maximumChannel = channel;
        }
      }
    }
  }
  if (samples == 0) {
    throw StateError(
      'Empty paper mask for y=' + firstY.toString() + '..' + endY.toString(),
    );
  }
  return _PixelMetrics(
    samples: samples,
    meanAbsoluteError: total / samples,
    p95: _percentile(histogram, samples, 0.95),
    p99: _percentile(histogram, samples, 0.99),
    maximum: maximum,
    maximumX: maximumX,
    maximumY: maximumY,
    maximumChannel: maximumChannel,
  );
}

String _pixelAt(Uint8List pixels, int x, int y) {
  final offset = (y * _width + x) * 4;
  return '($x,$y)=' +
      pixels[offset].toString() +
      ',' +
      pixels[offset + 1].toString() +
      ',' +
      pixels[offset + 2].toString();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('diagnoses paper sampling and each material composite layer', () async {
    final archive = await RuntimeAssetArchive.load();
    final images = await PrinterStageImages.load(archive);
    final rawUnwrapped = await PrinterPaperSurfaceGrid.prepareMaterialTexture(
      images.background,
    );
    final rawShader = ui.ImageShader(
      rawUnwrapped,
      ui.TileMode.decal,
      ui.TileMode.decal,
      _identityTransform(),
    );
    final maskImage = await _makePaperMask();
    final rendered = <String, ui.Image>{};
    try {
      expect(images.background.width, _width);
      expect(images.background.height, _height);
      expect(rawUnwrapped.width, _width);
      expect(rawUnwrapped.height, PrinterPaperSurfaceGrid.materialHeight);

      // All screen outputs use the production painter and the same material
      // mesh. This single-texture shader isolates UV/sampling from split
      // math.
      rendered['unwrapped-single'] = await _paintProductionStage(
        images,
        mode: PrinterPaperSurfaceDiagnosticMode.unwrappedSingle,
        diagnosticShader: rawShader,
      );
      rendered['base-only'] = await _paintProductionStage(
        images,
        mode: PrinterPaperSurfaceDiagnosticMode.baseOnly,
      );
      rendered['illumination-only'] = await _paintProductionStage(
        images,
        mode: PrinterPaperSurfaceDiagnosticMode.illuminationOnly,
      );
      rendered['composite'] = await _paintProductionStage(
        images,
        mode: PrinterPaperSurfaceDiagnosticMode.composite,
      );

      final reference = await _readRgba(images.background);
      final mask = await _readRgba(maskImage);
      final output = Directory('build/paper-grid-preview/approach-c-diagnostic')
        ..createSync(recursive: true);
      final report = StringBuffer()
        ..writeln('PFP Printer — paper split diagnostic')
        ..writeln('Source: official background, unchanged')
        ..writeln('Painter: production PrinterStagePainter + same surface mesh')
        ..writeln('No artwork, feed, clean plate, generated texture or APK')
        ..writeln('Mask: measured paper boundary path; x=100..1435')
        ..writeln('Metric channels: RGB byte values; alpha excluded')
        ..writeln('');
      final pixelBuffers = <String, Uint8List>{};
      for (final entry in rendered.entries) {
        final pixels = await _readRgba(entry.value);
        pixelBuffers[entry.key] = pixels;
        final fileName = 'paper-diagnostic-' + entry.key + '.png';
        await File(output.path + '/' + fileName)
            .writeAsBytes(await _encodePng(entry.value), flush: true);
        report
          ..writeln('[' + entry.key + ']')
          ..writeln('whole y=350..1535')
          ..write(_measure(pixels, reference, mask, firstY: 350, endY: _height))
          ..writeln('flat-upper y=350..650')
          ..write(_measure(pixels, reference, mask, firstY: 350, endY: 650))
          ..writeln('flat-middle y=650..900')
          ..write(_measure(pixels, reference, mask, firstY: 650, endY: 900))
          ..writeln('transition y=900..1220')
          ..write(_measure(pixels, reference, mask, firstY: 900, endY: 1220))
          ..writeln('curl y=1220..1535')
          ..write(
            _measure(pixels, reference, mask, firstY: 1220, endY: _height),
          )
          ..writeln('');
      }

      await File(output.path + '/paper-diagnostic-raw-unwrapped.png')
          .writeAsBytes(await _encodePng(rawUnwrapped), flush: true);
      await File(output.path + '/paper-diagnostic-mask.png')
          .writeAsBytes(await _encodePng(maskImage), flush: true);

      final compositeMetrics = _measure(
        pixelBuffers['composite']!,
        reference,
        mask,
        firstY: 350,
        endY: _height,
      );
      report
        ..writeln('[composite pixel-difference gate]')
        ..write(compositeMetrics);

      const locations = <({String name, double u, double v})>[
        (name: 'flat-upper', u: 0.50, v: 0.10),
        (name: 'flat-middle', u: 0.50, v: 0.30),
        (name: 'flat-lower', u: 0.50, v: 0.50),
        (name: 'transition', u: 0.50, v: 0.68),
        (name: 'curl', u: 0.50, v: 0.90),
      ];
      report.writeln('[sampled screen pixels]');
      for (final location in locations) {
        final screen = PrinterPaperSurfaceGrid.pointAt(
          u: location.u,
          v: location.v,
        );
        final x = screen.dx.round().clamp(0, _width - 1).toInt();
        final y = screen.dy.round().clamp(0, _height - 1).toInt();
        report.writeln(
          location.name +
              ' material=(' +
              location.u.toString() +
              ',' +
              location.v.toString() +
              ') screen=(' +
              x.toString() +
              ',' +
              y.toString() +
              ')',
        );
        report.writeln('source ' + _pixelAt(reference, x, y));
        for (final entry in pixelBuffers.entries) {
          report.writeln(entry.key + ' ' + _pixelAt(entry.value, x, y));
        }
      }
      await File(output.path + '/paper-surface-diagnostic-metrics.txt')
          .writeAsString(report.toString(), flush: true);
      print(report.toString());
      expect(compositeMetrics.meanAbsoluteError, lessThan(1.5));
      expect(compositeMetrics.p95, lessThanOrEqualTo(4));
      expect(compositeMetrics.p99, lessThanOrEqualTo(8));
      expect(compositeMetrics.maximum, lessThanOrEqualTo(32));
      await File(output.path + '/README.txt').writeAsString(
        'Diagnostic-only exports from production PrinterStagePainter.\n'
        'unwrapped-single isolates the original local-space texture\n'
        'and mesh.\n'
        'base-only shows normalized high-frequency residual.\n'
        'illumination-only shows the low-frequency map independently.\n'
        'composite is the current production two-map result.\n'
        'Metrics compare each stage against the untouched official\n'
        'background\n'
        'inside the same rasterized paper boundary mask and split\n'
        'y regions.\n'
        'Passing this diagnostic test is not visual acceptance\n'
        'of the material.\n',
        flush: true,
      );

      expect(rendered.length, 4);
      expect(report.length, greaterThan(1000));
      for (final name in [
        'paper-diagnostic-unwrapped-single.png',
        'paper-diagnostic-base-only.png',
        'paper-diagnostic-illumination-only.png',
        'paper-diagnostic-composite.png',
        'paper-diagnostic-raw-unwrapped.png',
        'paper-diagnostic-mask.png',
        'paper-surface-diagnostic-metrics.txt',
      ]) {
        expect(File(output.path + '/' + name).lengthSync(), greaterThan(1000));
      }
    } finally {
      for (final image in rendered.values) {
        image.dispose();
      }
      maskImage.dispose();
      rawUnwrapped.dispose();
      images.dispose();
    }
  });
}
