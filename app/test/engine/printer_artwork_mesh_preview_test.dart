import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_paper_surface_grid.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

const _artboardSize = Size(1536, 1536);
const _feedOffsets = <double>[0, 80, 140, 180, 220];

Future<ui.Image> _buildDiagnosticArtwork() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final horizontal = ui.Paint()
    ..color = const ui.Color(0xE8D84B38)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 5
    ..isAntiAlias = true;
  final vertical = ui.Paint()
    ..color = const ui.Color(0xE82F70C7)
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 5
    ..isAntiAlias = true;

  for (var row = 0; row < PrinterPaperSurfaceGrid.rowCount; row++) {
    final path = ui.Path()
      ..moveTo(PrinterPaperSurfaceGrid.rowX[row].first, PrinterPaperSurfaceGrid.rowY[row]);
    for (var column = 1; column < PrinterPaperSurfaceGrid.columnCount; column++) {
      path.lineTo(
        PrinterPaperSurfaceGrid.rowX[row][column],
        PrinterPaperSurfaceGrid.rowY[row],
      );
    }
    canvas.drawPath(path, horizontal);
  }
  for (var column = 0; column < PrinterPaperSurfaceGrid.columnCount; column++) {
    final path = ui.Path()
      ..moveTo(
        PrinterPaperSurfaceGrid.rowX.first[column],
        PrinterPaperSurfaceGrid.rowY.first,
      );
    for (var row = 1; row < PrinterPaperSurfaceGrid.rowCount; row++) {
      path.lineTo(
        PrinterPaperSurfaceGrid.rowX[row][column],
        PrinterPaperSurfaceGrid.rowY[row],
      );
    }
    canvas.drawPath(path, vertical);
  }

  void drawMarker(ui.Rect rect, ui.Color color) {
    final shape = ui.RRect.fromRectAndRadius(
      rect,
      const ui.Radius.circular(18),
    );
    canvas.drawRRect(shape, ui.Paint()..color = color.withAlpha(42));
    canvas.drawRRect(
      shape,
      ui.Paint()
        ..color = color
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 12
        ..isAntiAlias = true,
    );
    canvas.drawLine(
      ui.Offset(rect.left + 30, rect.center.dy),
      ui.Offset(rect.right - 30, rect.center.dy),
      ui.Paint()
        ..color = color.withAlpha(210)
        ..strokeWidth = 5,
    );
  }

  drawMarker(
    const ui.Rect.fromLTRB(390, 360, 1145, 520),
    const ui.Color(0xFF56A7D8),
  );
  drawMarker(
    const ui.Rect.fromLTRB(300, 590, 1210, 760),
    const ui.Color(0xFF79A75C),
  );
  drawMarker(
    const ui.Rect.fromLTRB(240, 830, 1280, 1010),
    const ui.Color(0xFFD59A3D),
  );
  // This last-card marker reaches the orange curl boundary at offset 220.
  drawMarker(
    const ui.Rect.fromLTRB(190, 1080, 1340, 1230),
    const ui.Color(0xFFD35C9A),
  );
  // This marker below the last card tests progressive body clipping.
  drawMarker(
    const ui.Rect.fromLTRB(120, 1280, 1410, 1390),
    const ui.Color(0xFF8B79C5),
  );

  final picture = recorder.endRecording();
  try {
    return await picture.toImage(1536, 1536);
  } finally {
    picture.dispose();
  }
}

Future<Uint8List> _capture({
  required WidgetTester tester,
  required PrinterStageImages images,
  required ui.Image artwork,
  required double feedOffsetPx,
}) async {
  final key = GlobalKey();
  final frame = PrinterStageFrame(
    crossbarRect: PrinterStageGeometry.crossbarRect,
    leftSliderRect: PrinterStageGeometry.leftSliderRect,
    rightSliderRect: PrinterStageGeometry.rightSliderRect,
    printHeadRect: PrinterStageGeometry.printHeadRect,
    preparedArtworkLayer: artwork,
    useArtworkMesh: true,
    artworkMeshFeedOffsetPx: feedOffsetPx,
  );
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox(
            width: _artboardSize.width,
            height: _artboardSize.height,
            child: PrinterStage(images: images, frame: frame),
          ),
        ),
      ),
    ),
  );
  await tester.pump();

  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final result = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('Approach B PNG encoding failed.');
      return Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  });
  if (result == null) throw StateError('Approach B PNG capture returned null.');
  return result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'exports Approach B previews from the runtime Canvas painter',
    (tester) async {
      tester.view.physicalSize = _artboardSize;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late PrinterStageImages stageImages;
      late ui.Image artwork;
      await tester.runAsync(() async {
        final archive = await RuntimeAssetArchive.load();
        stageImages = await PrinterStageImages.load(archive);
        artwork = await _buildDiagnosticArtwork();
      });
      addTearDown(stageImages.dispose);
      addTearDown(artwork.dispose);

      final output = Directory('build/paper-grid-preview/approach-b');
      if (output.existsSync()) output.deleteSync(recursive: true);
      await output.create(recursive: true);

      for (final offset in _feedOffsets) {
        final png = await _capture(
          tester: tester,
          images: stageImages,
          artwork: artwork,
          feedOffsetPx: offset,
        );
        final suffix = offset.toStringAsFixed(0).padLeft(3, '0');
        await tester.runAsync(() async {
          await File(output.path + '/approach-b-feed-' + suffix + '.png')
              .writeAsBytes(png, flush: true);
        });
      }

      final files = output.listSync().whereType<File>().toList();
      expect(files, hasLength(_feedOffsets.length));
      for (final file in files) {
        expect(file.lengthSync(), greaterThan(1000));
      }
    },
  );
}
