import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_artwork_composer.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

import 'test_font_loader.dart';

const _stageWidth = 1536.0;
const _stageHeight = 1536.0;
const _bannerHeight = 88.0;
const _previewHeight = _stageHeight + _bannerHeight;
const _fixtureLabel = 'DATA AVATAR & TEKS CONTOH — BUKAN DATA LIVE';

const _freeSmallProfiles = [
  '01_free_classic',
  '02_small_rose',
  '03_small_ribbon',
];

Future<Uint8List> _avatarFixture() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);

  canvas.drawRect(
    const ui.Rect.fromLTWH(0, 0, 512, 512),
    ui.Paint()
      ..shader = ui.Gradient.linear(ui.Offset(0, 0), ui.Offset(512, 512), [
        ui.Color(0xFFDDEBF3),
        ui.Color(0xFF8BAFC5),
      ]),
  );
  canvas.drawOval(
    const ui.Rect.fromLTWH(74, 292, 364, 260),
    ui.Paint()..color = const ui.Color(0xFF244F69),
  );
  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      const ui.Rect.fromLTWH(224, 258, 64, 92),
      const ui.Radius.circular(20),
    ),
    ui.Paint()..color = const ui.Color(0xFFB97855),
  );
  canvas.drawCircle(
    const ui.Offset(256, 206),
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
  canvas.drawArc(
    const ui.Rect.fromLTWH(224, 248, 64, 40),
    0.15,
    2.8,
    false,
    ui.Paint()
      ..color = const ui.Color(0xFF874F43)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 6,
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

Future<Uint8List> _capturePreview({
  required PrinterStageImages images,
  required ui.Image artwork,
  required String title,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    const ui.Rect.fromLTWH(0, 0, _stageWidth, _bannerHeight),
    ui.Paint()..color = const ui.Color(0xFFF0F3F5),
  );

  final labelBuilder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            textDirection: ui.TextDirection.ltr,
            fontFamily: 'Roboto',
            fontSize: 23,
            fontWeight: ui.FontWeight.w700,
            maxLines: 1,
          ),
        )
        ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF263746)))
        ..addText(_fixtureLabel);
  final label = labelBuilder.build()
    ..layout(const ui.ParagraphConstraints(width: _stageWidth - 60));
  canvas.drawParagraph(label, const ui.Offset(30, 10));

  final titleBuilder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            textDirection: ui.TextDirection.ltr,
            fontFamily: 'Roboto',
            fontSize: 21,
            maxLines: 1,
          ),
        )
        ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF526575)))
        ..addText(title);
  final titleParagraph = titleBuilder.build()
    ..layout(const ui.ParagraphConstraints(width: _stageWidth - 60));
  canvas.drawParagraph(titleParagraph, const ui.Offset(30, 43));

  final frame = PrinterStageFrame(
    crossbarRect: PrinterStageGeometry.crossbarRect,
    leftSliderRect: PrinterStageGeometry.leftSliderRect,
    rightSliderRect: PrinterStageGeometry.rightSliderRect,
    printHeadRect: PrinterStageGeometry.printHeadRect,
    preparedArtworkLayer: artwork,
  );
  canvas.save();
  canvas.translate(0, _bannerHeight);
  // Use the exact production CustomPainter. No widget tree, fake scheduler,
  // pump, tester.runAsync, or RenderRepaintBoundary capture is involved.
  PrinterStagePainter(
    images,
    frame,
  ).paint(canvas, const ui.Size(_stageWidth, _stageHeight));
  canvas.restore();

  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(
      _stageWidth.toInt(),
      _previewHeight.toInt(),
    );
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw StateError('Preview PNG could not be encoded.');
      }
      return Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

Future<Uint8List> _buildContactSheet(List<Uint8List> previewPngs) async {
  const columns = 3;
  const tileWidth = 512.0;
  const tileHeight = _previewHeight / 3;
  const sheetWidth = 1536;
  const sheetHeight = 2707;

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0xFFE5E9ED), ui.BlendMode.src);

  for (var index = 0; index < previewPngs.length; index++) {
    final codec = await ui.instantiateImageCodec(
      previewPngs[index],
      targetWidth: tileWidth.toInt(),
    );
    final frame = await codec.getNextFrame();
    try {
      final column = index % columns;
      final row = index ~/ columns;
      canvas.drawImageRect(
        frame.image,
        ui.Rect.fromLTWH(
          0,
          0,
          frame.image.width.toDouble(),
          frame.image.height.toDouble(),
        ),
        ui.Rect.fromLTWH(
          column * tileWidth,
          row * tileHeight,
          tileWidth,
          tileHeight,
        ),
        ui.Paint()..filterQuality = ui.FilterQuality.medium,
      );
    } finally {
      frame.image.dispose();
      codec.dispose();
    }
  }

  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(sheetWidth, sheetHeight);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('Contact sheet could not be encoded.');
      return Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadPrinterTestFonts();
  });

  test(
    'exports complete printer previews for every approved static template',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final stageImages = await PrinterStageImages.load(archive);
      final avatar = await _avatarFixture();
      try {
        final composer = PrinterArtworkComposer(archive);
        final outputDirectory = Directory('build/visual-previews');
        if (outputDirectory.existsSync()) {
          outputDirectory.deleteSync(recursive: true);
        }
        outputDirectory.createSync(recursive: true);

        final exportedPngs = <Uint8List>[];
        final exportedNames = <String>[];

        Future<void> writePreview({
          required String fileName,
          required String title,
          required Future<ui.Image> Function() prepareArtwork,
        }) async {
          ui.Image? artwork;
          try {
            artwork = await prepareArtwork();
            final bytes = await _capturePreview(
              images: stageImages,
              artwork: artwork,
              title: title,
            );
            await File('build/visual-previews/' + fileName)
                .writeAsBytes(bytes, flush: true);
            exportedPngs.add(bytes);
            exportedNames.add(fileName);
          } finally {
            artwork?.dispose();
          }
        }

        const sheetCapacities = {
          'T1': 4,
          'T2': 4,
          'T3': 5,
          'T4': 5,
          'T5': 6,
          'T6': 6,
        };

        for (final entry in sheetCapacities.entries) {
          final sheetId = entry.key;
          final capacity = entry.value;
          await writePreview(
            fileName: 'free-small-' + sheetId + '.png',
            title:
                'FREE / SMALL — ' +
                sheetId +
                ' — ' +
                capacity.toString() +
                ' kartu contoh',
            prepareArtwork: () => composer.prepareFreeSmallSheet(
              sheetTemplateId: sheetId,
              cards: [
                for (var index = 0; index < capacity; index++)
                  PrinterCardArtworkInput(
                    templateId:
                        _freeSmallProfiles[index % _freeSmallProfiles.length],
                    avatarBytes: avatar,
                    displayName:
                        'CONTOH ' + (index + 1).toString().padLeft(2, '0'),
                  ),
              ],
            ),
          );
        }

        const giftTemplates = [
          '04_large_spotlight',
          '05_large_comet',
          '06_very_large_emerald',
          '07_very_large_diamond',
          '08_super_ruby_crown',
          '09_super_ruby_flourish',
        ];
        for (final templateId in giftTemplates) {
          await writePreview(
            fileName: 'large-plus-' + templateId + '.png',
            title: 'LARGE+ — ' + templateId,
            prepareArtwork: () => composer.prepareStandaloneGift(
              PrinterCardArtworkInput(
                templateId: templateId,
                avatarBytes: avatar,
                displayName: 'CONTOH PENGIRIM',
                gratitudeText: 'TERIMA KASIH',
                followText: 'FOLLOW @PFP',
              ),
            ),
          );
        }

        const dedicationTemplates = [
          '10_dedication_large',
          '11_dedication_very_large',
          '12_dedication_super',
        ];
        for (final templateId in dedicationTemplates) {
          await writePreview(
            fileName: 'dedication-' + templateId + '.png',
            title: 'DEDICATION — ' + templateId,
            prepareArtwork: () => composer.prepareDedication(
              PrinterDedicationArtworkInput(
                templateId: templateId,
                headline: 'APRESIASI',
                message: 'Terima kasih atas dukunganmu.',
                recipientName: 'CONTOH PENGIRIM',
              ),
            ),
          );
        }

        if (exportedPngs.length != 15 || exportedNames.length != 15) {
          throw StateError(
            'Expected 15 full-stage previews; got ' +
                exportedPngs.length.toString(),
          );
        }

        final contactSheet = await _buildContactSheet(exportedPngs);
        await File('build/visual-previews/preview-contact-sheet.png')
            .writeAsBytes(contactSheet, flush: true);
        await File('build/visual-previews/README.txt').writeAsString(
          'PFP Printer M2 static composition previews\\n'
          'All images are captured using the production PrinterStagePainter.\\n'
          'Every preview is marked as sample avatar/text, not LIVE data.\\n'
          '15 full-resolution PNGs cover Free/Small T1-T6, Large+ 04-09, '
          'and Dedication 10-12. preview-contact-sheet.png is the overview.\\n',
          flush: true,
        );

        expect(contactSheet, isNotEmpty);
        expect(
          File('build/visual-previews/preview-contact-sheet.png').lengthSync(),
          greaterThan(1000),
        );
        expect(
          Directory('build/visual-previews')
              .listSync()
              .whereType<File>()
              .length,
          17,
        );
      } finally {
        stageImages.dispose();
      }
    },
  );
}
