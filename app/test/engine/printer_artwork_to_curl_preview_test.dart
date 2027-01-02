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
  List<List<ui.Offset>> slots,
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
    artworkSlotQuads: slots,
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

  test(
    'exports real Free/Small artwork through all five curl states',
    () async {
      await _loadFonts();
      final archive = await RuntimeAssetArchive.load();
      final composer = PrinterArtworkComposer(archive);
      final stageImages = await PrinterStageImages.load(archive);
      final avatar = await _avatarFixture();
      final output = Directory('build/visual-previews');
      if (output.existsSync()) output.deleteSync(recursive: true);
      output.createSync(recursive: true);

      const thumbSize = 307.2;
      const labelHeight = 32.0;
      final contactRecorder = ui.PictureRecorder();
      final contactCanvas = ui.Canvas(contactRecorder);
      contactCanvas.drawColor(const ui.Color(0xFFE9EDF0), ui.BlendMode.src);
      final thumbs = <ui.Image>[];
      final labels = <String>[];
      const states = <double>[0, 0.25, 0.5, 0.75, 1];
      const profiles = <String>[
        '01_free_classic',
        '02_small_rose',
        '03_small_ribbon',
      ];

      try {
        for (var pattern = 1; pattern <= 6; pattern++) {
          final sheet = 'T$pattern';
          final slots = PrinterArtworkToCurl.readSlotQuads(archive, sheet);
          final artwork = await composer.prepareFreeSmallSheet(
            sheetTemplateId: sheet,
            cards: [
              for (var i = 0; i < slots.length; i++)
                PrinterCardArtworkInput(
                  templateId: profiles[i % profiles.length],
                  avatarBytes: avatar,
                  displayName: 'CONTOH ${i + 1}',
                ),
            ],
          );
          try {
            for (final progress in states) {
              final image = await _renderStage(
                stageImages,
                artwork,
                slots,
                progress,
              );
              try {
                final state = (progress * 100).round().toString().padLeft(
                  3,
                  '0',
                );
                final fileName = 'free-small-$sheet-$state.png';
                final bytes = await _pngBytes(image);
                await File('${output.path}/$fileName')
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
                labels.add('$sheet  $state%');
              } finally {
                image.dispose();
              }
            }
          } finally {
            artwork.dispose();
          }
        }

        for (var i = 0; i < thumbs.length; i++) {
          final x = (i % 5) * thumbSize;
          final row = i ~/ 5;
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
            ui.Offset(x + 8, row * (thumbSize + labelHeight) + 5),
          );
          painter.dispose();
        }

        final picture = contactRecorder.endRecording();
        try {
          final sheet = await picture.toImage(
            1536,
            (6 * (thumbSize + labelHeight)).round(),
          );
          try {
            await File('${output.path}/preview-contact-sheet.png')
                .writeAsBytes(await _pngBytes(sheet), flush: true);
          } finally {
            sheet.dispose();
          }
        } finally {
          picture.dispose();
        }

        await File('${output.path}/README.txt').writeAsString(
          'PFP Printer M2 Task 1 artwork-to-curl preview\n'
          'Free/Small V3 T1-T6, each in 0/25/50/75/100 percent states.\n'
          'Full-size PNGs contain the official static background, original card ornament layers, sample avatar and sample text.\n'
          'PNG-only validation: no APK is built.\n',
          flush: true,
        );
        expect(thumbs.length, 30);
        expect(output.listSync().whereType<File>().length, 32);
      } finally {
        for (final image in thumbs) {
          image.dispose();
        }
        stageImages.dispose();
      }
    },
  );
}
