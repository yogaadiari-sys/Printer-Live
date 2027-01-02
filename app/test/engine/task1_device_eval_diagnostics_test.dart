import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/print_timeline.dart';
import 'package:pfp_printer_app/engine/printer_artwork_composer.dart';
import 'package:pfp_printer_app/engine/printer_artwork_to_curl.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';
import 'package:pfp_printer_app/engine/synthetic_print_job.dart';
import 'package:pfp_printer_app/engine/task1_free_small_runtime.dart';

const _validatedSourceSha = String.fromEnvironment(
  'PFP_VALIDATED_SOURCE_SHA',
  defaultValue: 'source-sha-unavailable',
);

Future<void> _loadDeviceEvalFonts() async {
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

Future<Uint8List> _makeDeviceEvalAvatar() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    const ui.Rect.fromLTWH(0, 0, 512, 512),
    ui.Paint()
      ..shader = ui.Gradient.linear(
        const ui.Offset(20, 20),
        const ui.Offset(490, 490),
        const [ui.Color(0xFFDDEBF3), ui.Color(0xFF8BAFC5)],
      ),
  );
  canvas.drawOval(
    const ui.Rect.fromLTWH(75, 300, 365, 255),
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
    if (data == null) throw StateError('Could not encode diagnostics avatar.');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
  }
}

PrintTimelineFrame _sampleSegment(
  PrintTimeline timeline,
  MotionSegment segment, {
  double progress = 0.72,
}) {
  final safeProgress = progress.clamp(0.0, 1.0).toDouble();
  final offset = Duration(
    microseconds: (segment.duration.inMicroseconds * safeProgress).round(),
  );
  return timeline.frameAt(segment.start + offset);
}

MotionSegment _findSegment(
  PrintMotionProfile profile,
  PrinterMotionPhase phase, {
  int? cardIndex,
  int? passIndex,
}) {
  return profile.segments.firstWhere(
    (segment) =>
        segment.phase == phase &&
        (cardIndex == null || segment.cardIndex == cardIndex) &&
        (passIndex == null || segment.passIndex == passIndex),
  );
}

void _drawText(
  ui.Canvas canvas,
  String value,
  ui.Offset position, {
  double fontSize = 16,
  ui.Color color = const ui.Color(0xFF243746),
  FontWeight weight = FontWeight.w600,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: value,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: fontSize,
        color: color,
        fontWeight: weight,
      ),
    ),
    textDirection: ui.TextDirection.ltr,
    maxLines: 1,
  )..layout(maxWidth: 1500);
  painter.paint(canvas, position);
  painter.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'exports one runtime Canvas diagnostic contact sheet for T1-T6',
    () async {
      await _loadDeviceEvalFonts();

      final archive = await RuntimeAssetArchive.load();
      final images = await PrinterStageImages.load(archive);
      final composer = PrinterArtworkComposer(archive);
      final avatar = await _makeDeviceEvalAvatar();

      const tileSize = 256.0;
      const labelWidth = 176.0;
      const headerHeight = 54.0;
      const rowGap = 8.0;
      const rowLabels = <String>[
        'Pendekatan head',
        'Artwork scan 1',
        'Artwork scan 2',
        'Artwork scan 3',
        'Artwork scan 4',
        'Artwork scan 5',
        'Nama + footer',
        'Frame clockwise',
        'Wait next card',
        'Transfer card',
        'Return: naik',
        'Return: tengah',
        'Whole-sheet curl',
      ];
      final output = Directory('build/device-eval-diagnostics');
      if (output.existsSync()) output.deleteSync(recursive: true);
      output.createSync(recursive: true);

      final width = (labelWidth + 6 * tileSize).round();
      final height =
          (headerHeight + rowLabels.length * (tileSize + rowGap)).round();
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawColor(const ui.Color(0xFFF3F6F8), ui.BlendMode.src);
      _drawText(
        canvas,
        'PFP PRINTER — TASK 1 DEVICE EVALUATION',
        const ui.Offset(18, 15),
        fontSize: 22,
        weight: FontWeight.w700,
      );
      _drawText(
        canvas,
        'VALIDATED_SOURCE_SHA  $_validatedSourceSha',
        const ui.Offset(18, 38),
        fontSize: 10,
        color: const ui.Color(0xFF607584),
        weight: FontWeight.w400,
      );

      final patterns = List<String>.generate(6, (index) => 'T${index + 1}');
      final templates = const [
        '01_free_classic',
        '02_small_rose',
        '03_small_ribbon',
      ];
      try {
        for (var column = 0; column < patterns.length; column++) {
          _drawText(
            canvas,
            patterns[column],
            ui.Offset(labelWidth + column * tileSize + 8, 34),
            fontSize: 18,
            weight: FontWeight.w700,
          );
        }

        for (var column = 0; column < patterns.length; column++) {
          final sheetId = patterns[column];
          final slotCount = PrinterArtworkToCurl.readSlotCount(
            archive,
            sheetId,
          );
          final sheet = await composer.prepareFreeSmallSheetWithGeometry(
            sheetTemplateId: sheetId,
            cards: [
              for (var index = 0; index < slotCount; index++)
                PrinterCardArtworkInput(
                  templateId: templates[index % templates.length],
                  avatarBytes: avatar,
                  displayName: 'DEVICE USER ${index + 1}',
                  gratitudeText: 'TERIMA KASIH',
                  followText: 'IKUTI AKUN',
                ),
            ],
          );

          try {
            final slotOrder = List<int>.generate(
              slotCount,
              (index) => index,
            );
            final runtime = Task1FreeSmallRuntime(
              sheet: sheet,
              slotOrder: slotOrder,
            );
            const job = SyntheticPrintJob(
              id: 'task1-device-eval-diagnostics',
              kind: SyntheticPrintJobKind.free,
              templateId: '01_free_classic',
            );
            final timeline = PrintTimeline(runtime.profile);

            final samples = <PrintTimelineFrame>[
              _sampleSegment(
                timeline,
                _findSegment(
                  runtime.profile,
                  PrinterMotionPhase.verticalDescent,
                  cardIndex: 0,
                  passIndex: 0,
                ),
              ),
              for (var pass = 0; pass < 5; pass++)
                _sampleSegment(
                  timeline,
                  _findSegment(
                    runtime.profile,
                    PrinterMotionPhase.artworkSweep,
                    cardIndex: 0,
                    passIndex: pass,
                  ),
                ),
              _sampleSegment(
                timeline,
                _findSegment(
                  runtime.profile,
                  PrinterMotionPhase.nameSweep,
                  cardIndex: 0,
                ),
              ),
              _sampleSegment(
                timeline,
                _findSegment(
                  runtime.profile,
                  PrinterMotionPhase.frameTrace,
                  cardIndex: 0,
                ),
                progress: 0.82,
              ),
              _sampleSegment(
                timeline,
                _findSegment(
                  runtime.profile,
                  PrinterMotionPhase.awaitingNextCard,
                ),
                progress: 0,
              ),
              _sampleSegment(
                timeline,
                _findSegment(
                  runtime.profile,
                  PrinterMotionPhase.cardTransfer,
                ),
              ),
              _sampleSegment(
                timeline,
                _findSegment(
                  runtime.profile,
                  PrinterMotionPhase.returnToStandby,
                  passIndex: 0,
                ),
              ),
              _sampleSegment(
                timeline,
                _findSegment(
                  runtime.profile,
                  PrinterMotionPhase.returnToStandby,
                  passIndex: 1,
                ),
              ),
              _sampleSegment(
                timeline,
                _findSegment(
                  runtime.profile,
                  PrinterMotionPhase.wholeSheetCurl,
                ),
                progress: 0.95,
              ),
            ];

            expect(samples.length, rowLabels.length);
            for (var row = 0; row < samples.length; row++) {
              final top = headerHeight + row * (tileSize + rowGap);
              _drawText(
                canvas,
                rowLabels[row],
                ui.Offset(12, top + 108),
                fontSize: 13,
              );

              final frame = runtime.resolveFrame(job, samples[row]);
              final left = labelWidth + column * tileSize;
              canvas.save();
              canvas.translate(left, top);
              canvas.scale(tileSize / 1536);
              PrinterStagePainter(images, frame).paint(
                canvas,
                const ui.Size(1536, 1536),
              );
              canvas.restore();

              canvas.drawRect(
                ui.Rect.fromLTWH(left, top, tileSize, tileSize),
                ui.Paint()
                  ..style = ui.PaintingStyle.stroke
                  ..strokeWidth = 1
                  ..color = const ui.Color(0xFFBCCAD2),
              );
            }
          } finally {
            sheet.dispose();
          }
        }

        final picture = recorder.endRecording();
        try {
          final contactSheet = await picture.toImage(width, height);
          try {
            final data = await contactSheet.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (data == null) {
              throw StateError('Could not encode device-evaluation PNG.');
            }
            await File(
              '${output.path}/task1-device-eval-diagnostics.png',
            ).writeAsBytes(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              flush: true,
            );
          } finally {
            contactSheet.dispose();
          }
        } finally {
          picture.dispose();
        }

        await File('${output.path}/VALIDATED_SOURCE_SHA.txt').writeAsString(
          '$_validatedSourceSha\n',
          flush: true,
        );
        await File('${output.path}/README.txt').writeAsString(
          'PFP Printer M2 Task 1 device-evaluation diagnostics\n'
          'One contact sheet rendered by the same PrinterStagePainter and Task1FreeSmallFrameResolver used by the APK.\n'
          'Columns: T1-T6. Rows: approach, five active artwork scans, name/footer, clockwise frame, next-card wait, transfer, return lift, return center, whole-sheet curl.\n'
          'All cards are synthetic fixtures. No LIVE adapter, production queue, or auto-print path is used.\n'
          'Audio is not included in this runtime build yet.\n'
          'VALIDATED_SOURCE_SHA: $_validatedSourceSha\n',
          flush: true,
        );

        expect(
          File('${output.path}/task1-device-eval-diagnostics.png').lengthSync(),
          greaterThan(10000),
        );
        expect(
          Directory('build/device-eval-diagnostics')
              .listSync()
              .whereType<File>()
              .length,
          3,
        );
      } finally {
        images.dispose();
      }
    },
    tags: 'task1-device-eval',
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
