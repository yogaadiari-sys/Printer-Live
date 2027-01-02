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

Future<ui.Image> _paintProductionStage(
  PrinterStageImages images, {
  required double feedProgress,
  required bool showGrid,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final frame = PrinterStageFrame.standby(
    paperFeedProgress: feedProgress,
    showPaperSurfaceDiagnosticGrid: showGrid,
  );
  PrinterStagePainter(images, frame).paint(canvas, const ui.Size(1536, 1536));
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(_width, _height);
  } finally {
    picture.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'exports idle and continuous paper-feed states from production painter',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final images = await PrinterStageImages.load(archive);
      final output = Directory('build/paper-grid-preview/approach-c-feed')
        ..createSync(recursive: true);
      final report = StringBuffer()
        ..writeln('PFP Printer — paper-surface material-feed preview')
        ..writeln('Painter: production PrinterStagePainter')
        ..writeln('Export: Canvas(PictureRecorder) -> PNG')
        ..writeln('Background: approved static background, unchanged')
        ..writeln('No artwork, backing asset, clean plate, or APK')
        ..writeln('Feed direction: material advances toward lower body edge')
        ..writeln(
          'Travel: ${PrinterPaperSurfaceGrid.maximumFeedTravelPixels} '
          'local material pixels',
        )
        ..writeln('');
      const progressValues = <double>[0, 0.25, 0.5, 0.75, 1];
      var exported = 0;
      try {
        for (final progress in progressValues) {
          final label = (progress * 100).round().toString().padLeft(3, '0');
          final offset =
              PrinterPaperSurfaceGrid.feedOffsetPixels(progress);
          report.writeln(
            'progress=${progress.toStringAsFixed(2)} offset=$offset',
          );
          for (final showGrid in <bool>[false, true]) {
            final image = await _paintProductionStage(
              images,
              feedProgress: progress,
              showGrid: showGrid,
            );
            try {
              final suffix = showGrid ? 'grid' : 'surface';
              final file = File(
                '${output.path}/paper-feed-$label-$suffix.png',
              );
              final bytes = await _encodePng(image);
              await file.writeAsBytes(bytes, flush: true);
              if (bytes.length < 1000) {
                throw StateError('PNG export unexpectedly small: ${file.path}');
              }
              exported++;
            } finally {
              image.dispose();
            }
          }
        }
        await File('${output.path}/README.txt').writeAsString(
          report.toString(),
          flush: true,
        );
        expect(exported, 10);
        expect(
          File('${output.path}/README.txt').lengthSync(),
          greaterThan(100),
        );
      } finally {
        images.dispose();
      }
      print(report.toString());
    },
  );
}
