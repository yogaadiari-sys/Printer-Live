import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_artwork_composer.dart';
import 'package:pfp_printer_app/engine/printer_artwork_to_curl.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

Future<void> _loadFonts() async {
  final roboto = FontLoader('Roboto')
    ..addFont(rootBundle.load('assets/fonts/roboto/Roboto[wdth,wght].ttf'))
    ..addFont(
      rootBundle.load('assets/fonts/roboto/Roboto-Italic[wdth,wght].ttf'),
    );
  await roboto.load();
  final serif = FontLoader('Roboto Serif')
    ..addFont(
      rootBundle.load(
        'assets/fonts/roboto_serif/RobotoSerif[GRAD,opsz,wdth,wght].ttf',
      ),
    )
    ..addFont(
      rootBundle.load(
        'assets/fonts/roboto_serif/RobotoSerif-Italic[GRAD,opsz,wdth,wght].ttf',
      ),
    );
  await serif.load();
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
    const ui.Rect.fromLTWH(72, 300, 368, 250),
    ui.Paint()..color = const ui.Color(0xFF244F69),
  );
  canvas.drawCircle(
    const ui.Offset(256, 210),
    112,
    ui.Paint()..color = const ui.Color(0xFFCE956F),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(512, 512);
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('Could not encode sample avatar.');
    return Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  } finally {
    image.dispose();
  }
}

Future<ui.Image> _renderStage(
  PrinterStageImages images,
  ui.Image artwork,
  double progress,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final frame = PrinterStageFrame(
    crossbarRect: PrinterStageGeometry.crossbarRect,
    leftSliderRect: PrinterStageGeometry.leftSliderRect,
    rightSliderRect: PrinterStageGeometry.rightSliderRect,
    printHeadRect: PrinterStageGeometry.printHeadRect,
    preparedArtworkLayer: artwork,
    artworkToCurlProgress: progress,
  );
  PrinterStagePainter(images, frame).paint(canvas, const ui.Size(1536, 1536));
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(1536, 1536);
  } finally {
    picture.dispose();
  }
}

Future<Uint8List> _pngBytes(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  if (data == null) throw StateError('Could not encode preview PNG.');
  return Uint8List.fromList(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('maps the whole sheet through paper perspective and the fixed curl', () {
    final initial = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(510, 420),
      0,
    );
    expect(initial, const ui.Offset(510, 420));

    final originalLeft = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(400, 268),
      0,
    )!;
    final originalRight = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(600, 268),
      0,
    )!;
    final middleLeft = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(400, 268),
      0.5,
    )!;
    final middleRight = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(600, 268),
      0.5,
    )!;
    final leftSlotCenterBeforeFeed = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(535.4, 425.2),
      0,
    )!;
    final rightSlotCenterBeforeFeed = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(939.3, 416.3),
      0,
    )!;
    final leftSlotCenterDuringFeed = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(535.4, 425.2),
      0.6,
    )!;
    final rightSlotCenterDuringFeed = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(939.3, 416.3),
      0.6,
    )!;
    final curlStart = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(400, 268),
      1,
    )!;
    final curlEnd = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(400, 380),
      1,
    );
    final lowerRowEdgeDuringFeed = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(600, 636),
      0.6,
    );
    final upperLeftAtEnd = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(535.4, 360),
      1,
    );
    final upperRightAtEnd = PrinterArtworkToCurl.mapSheetPoint(
      const ui.Offset(939.3, 360),
      1,
    );

    expect(middleLeft.dy, greaterThan(650));
    expect(
      middleRight.dx - middleLeft.dx,
      greaterThan(originalRight.dx - originalLeft.dx),
    );
    expect(middleRight.dx - middleLeft.dx, greaterThan(230));
    expect(
      leftSlotCenterDuringFeed.dx,
      lessThan(leftSlotCenterBeforeFeed.dx),
    );
    expect(
      rightSlotCenterDuringFeed.dx,
      greaterThan(rightSlotCenterBeforeFeed.dx),
    );
    expect(
      rightSlotCenterDuringFeed.dx - leftSlotCenterDuringFeed.dx,
      greaterThan(
        rightSlotCenterBeforeFeed.dx - leftSlotCenterBeforeFeed.dx,
      ),
    );
    expect(curlStart.dy, inInclusiveRange(1280, 1300));
    expect(curlEnd, isNotNull);
    final visibleCurlEnd = curlEnd!;
    expect(visibleCurlEnd.dy, inInclusiveRange(1425, 1435));
    expect(visibleCurlEnd.dx, greaterThan(curlStart.dx));
    expect(lowerRowEdgeDuringFeed, isNotNull);
    expect(upperLeftAtEnd, isNotNull);
    expect(upperRightAtEnd, isNotNull);
    // The card centers pass behind the printer, but the upper-row portions
    // touching the visible curl face must remain mapped on the sheet surface.
    expect(
      PrinterArtworkToCurl.mapSheetPoint(
        const ui.Offset(535.4, 425.2),
        1,
      ),
      isNull,
    );
    expect(
      PrinterArtworkToCurl.mapSheetPoint(
        const ui.Offset(939.3, 416.3),
        1,
      ),
      isNull,
    );
    expect(
      PrinterArtworkToCurl.mapSheetPoint(const ui.Offset(600, 636), 1),
      isNull,
    );
    expect(
      PrinterArtworkToCurl.mapSheetPoint(const ui.Offset(400, 390), 1),
      isNull,
    );
    expect(
      PrinterArtworkToCurl.mapSheetPoint(const ui.Offset(600, 700), 1),
      isNull,
    );
    expect(
      PrinterArtworkToCurl.mapSheetPoint(const ui.Offset(400, 268), 1)!.dx,
      lessThan(
        PrinterArtworkToCurl.mapSheetPoint(const ui.Offset(600, 268), 1)!.dx,
      ),
    );
  });

  test(
    'exports six real full-sheet animations from the production Canvas painter',
    () async {
      await _loadFonts();
      final archive = await RuntimeAssetArchive.load();
      final composer = PrinterArtworkComposer(archive);
      final stageImages = await PrinterStageImages.load(archive);
      final avatar = await _avatarFixture();
      final output = Directory('build/visual-previews');
      if (output.existsSync()) output.deleteSync(recursive: true);
      output.createSync(recursive: true);
      final framesRoot = Directory('${output.path}/frames')
        ..createSync(recursive: true);

      const thumbSize = 512.0;
      const labelHeight = 32.0;
      const framesPerTemplate = 17;
      const keyFrames = <int>[0, 8, 16];
      final thumbs = <ui.Image>[];
      final labels = <String>[];
      const profiles = <String>[
        '01_free_classic',
        '02_small_rose',
        '03_small_ribbon',
      ];

      try {
        for (var pattern = 1; pattern <= 6; pattern++) {
          final sheet = 'T${pattern}';
          final slotCount = PrinterArtworkToCurl.readSlotCount(archive, sheet);
          final artwork = await composer.prepareFreeSmallSheet(
            sheetTemplateId: sheet,
            cards: [
              for (var i = 0; i < slotCount; i++)
                PrinterCardArtworkInput(
                  templateId: profiles[i % profiles.length],
                  avatarBytes: avatar,
                  displayName: 'CONTOH ${i + 1}',
                ),
            ],
          );
          final templateFrames = Directory('${framesRoot.path}/${sheet}')
            ..createSync(recursive: true);

          try {
            for (
              var frameIndex = 0;
              frameIndex < framesPerTemplate;
              frameIndex++
            ) {
              final progress = frameIndex / (framesPerTemplate - 1);
              final image = await _renderStage(stageImages, artwork, progress);
              try {
                final bytes = await _pngBytes(image);
                final frameName =
                    'frame-${frameIndex.toString().padLeft(3, '0')}.png';
                await File('${templateFrames.path}/${frameName}')
                    .writeAsBytes(bytes, flush: true);

                if (keyFrames.contains(frameIndex)) {
                  final percent = (progress * 100).round();
                  final stillName =
                      'free-small-${sheet}-${percent.toString().padLeft(3, '0')}.png';
                  await File('${output.path}/${stillName}')
                      .writeAsBytes(bytes, flush: true);
                  final codec = await ui.instantiateImageCodec(
                    bytes,
                    targetWidth: thumbSize.round(),
                  );
                  try {
                    thumbs.add((await codec.getNextFrame()).image);
                  } finally {
                    codec.dispose();
                  }
                  labels.add('${sheet}  ${percent}%');
                }
              } finally {
                image.dispose();
              }
            }
          } finally {
            artwork.dispose();
          }
        }

        final contactRecorder = ui.PictureRecorder();
        final contactCanvas = ui.Canvas(contactRecorder);
        contactCanvas.drawColor(const ui.Color(0xFFE9EDF0), ui.BlendMode.src);
        for (var i = 0; i < thumbs.length; i++) {
          final column = i % 3;
          final row = i ~/ 3;
          final x = column * thumbSize;
          final y = row * (thumbSize + labelHeight) + labelHeight;
          contactCanvas.drawImageRect(
            thumbs[i],
            ui.Rect.fromLTWH(
              0,
              0,
              thumbs[i].width.toDouble(),
              thumbs[i].height.toDouble(),
            ),
            ui.Rect.fromLTWH(x, y, thumbSize, thumbSize),
            ui.Paint()..filterQuality = ui.FilterQuality.medium,
          );
          final painter = TextPainter(
            text: TextSpan(
              text: labels[i],
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 18,
                color: ui.Color(0xFF263746),
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: ui.TextDirection.ltr,
          )..layout(maxWidth: thumbSize);
          painter.paint(
            contactCanvas,
            ui.Offset(x + 8, row * (thumbSize + labelHeight) + 6),
          );
          painter.dispose();
        }

        final picture = contactRecorder.endRecording();
        try {
          final contact = await picture.toImage(
            1536,
            (6 * (thumbSize + labelHeight)).round(),
          );
          try {
            await File('${output.path}/preview-contact-sheet.png')
                .writeAsBytes(await _pngBytes(contact), flush: true);
          } finally {
            contact.dispose();
          }
        } finally {
          picture.dispose();
        }

        await File('${output.path}/README.txt').writeAsString(
          'PFP Printer M2 Task 1 whole-sheet curl preview\n'
          'Six animated GIFs: Free/Small V3 T1-T6.\n'
          'Each GIF is generated from 17 full-resolution frames rendered by PrinterStagePainter.\n'
          '0% shows the full approved sheet; artwork feeds toward the front using the background paper perspective.\n'
          'The same sheet surface follows the fixed curl contour; upper rows remain visible while lower rows pass behind the body.\n'
          'GIFs are assembled from frames/ by app/tool/create_task1_gifs.py.\n'
          'No APK is built for this visual-preview gate.\n',
          flush: true,
        );

        expect(thumbs.length, 18);
        expect(
          framesRoot.listSync(recursive: true).whereType<File>().length,
          6 * framesPerTemplate,
        );
        expect(output.listSync().whereType<File>().length, 20);
      } finally {
        for (final image in thumbs) {
          image.dispose();
        }
        stageImages.dispose();
      }
    },
    tags: 'task1-curl-preview',
    timeout: const Timeout(Duration(minutes: 5)),
  );
}