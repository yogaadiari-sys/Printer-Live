import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/print_timeline.dart';
import 'package:pfp_printer_app/engine/printer_artwork_composer.dart';
import 'package:pfp_printer_app/engine/printer_engine_canvas.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';
import 'package:pfp_printer_app/engine/synthetic_print_job.dart';

import 'test_font_loader.dart';

Future<Uint8List> _avatarFixture() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0xFFB7D5E8), ui.BlendMode.src);
  canvas.drawCircle(
    const ui.Offset(180, 180),
    120,
    ui.Paint()..color = const ui.Color(0xFF285D86),
  );
  canvas.drawCircle(
    const ui.Offset(330, 330),
    95,
    ui.Paint()..color = const ui.Color(0xFFE5B65A),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(512, 512);
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return Uint8List.fromList(
      data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  } finally {
    image.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadPrinterTestFonts();
  });

  test('projective transform maps all source corners to the approved quad', () {
    final source = ui.Rect.fromLTWH(70, 70, 1060, 1060);
    const target = <ui.Offset>[
      ui.Offset(346.923, 268.025),
      ui.Offset(751.192, 265.885),
      ui.Offset(746.446, 583.403),
      ui.Offset(297.119, 583.403),
    ];
    final transform = PrinterProjectiveTransform.fromRectToQuad(source, target);
    final mapped = <ui.Offset>[
      transform.transformPoint(source.topLeft),
      transform.transformPoint(source.topRight),
      transform.transformPoint(source.bottomRight),
      transform.transformPoint(source.bottomLeft),
    ];

    for (var index = 0; index < 4; index++) {
      expect(mapped[index].dx, closeTo(target[index].dx, 1e-6));
      expect(mapped[index].dy, closeTo(target[index].dy, 1e-6));
    }
    expect(transform.matrix4.length, 16);
  });

  test(
    'prepares a V3 six-slot Free/Small raster for the single Canvas stage',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final composer = PrinterArtworkComposer(archive);
      final avatar = await _avatarFixture();
      final profiles = [
        '01_free_classic',
        '02_small_rose',
        '03_small_ribbon',
        '01_free_classic',
        '02_small_rose',
        '03_small_ribbon',
      ];
      final prepared = await composer.prepareFreeSmallSheet(
        sheetTemplateId: 'T6',
        cards: [
          for (var index = 0; index < profiles.length; index++)
            PrinterCardArtworkInput(
              templateId: profiles[index],
              avatarBytes: avatar,
              displayName: index == 0
                  ? 'CONTOH PENGGUNA'
                  : 'CONTOH ' + (index + 1).toString(),
            ),
        ],
      );
      addTearDown(prepared.dispose);

      expect(prepared.width, 1536);
      expect(prepared.height, 1536);
      final pixels = await prepared.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      expect(pixels, isNotNull);
      final rgba = pixels!.buffer.asUint8List(
        pixels.offsetInBytes,
        pixels.lengthInBytes,
      );
      var visiblePixels = 0;
      for (var index = 3; index < rgba.length; index += 4) {
        if (rgba[index] != 0) visiblePixels++;
      }
      expect(visiblePixels, greaterThan(100));

      // Exercise every approved sheet pattern without changing its geometry;
      // the visual export test below fills all physical slots for T1-T6.
      for (var pattern = 1; pattern <= 5; pattern++) {
        final sheet = await composer.prepareFreeSmallSheet(
          sheetTemplateId: 'T' + pattern.toString(),
          cards: [
            PrinterCardArtworkInput(
              templateId: profiles[(pattern - 1) % profiles.length],
              avatarBytes: avatar,
              displayName: 'CONTOH POLA ' + pattern.toString(),
            ),
          ],
        );
        expect(sheet.width, 1536);
        expect(sheet.height, 1536);
        sheet.dispose();
      }
    },
  );

  test(
    'prepares the approved Large+ override and Dedication V2 raster',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final composer = PrinterArtworkComposer(archive);
      final avatar = await _avatarFixture();

      final large = await composer.prepareStandaloneGift(
        PrinterCardArtworkInput(
          templateId: '04_large_spotlight',
          avatarBytes: avatar,
          displayName: 'CONTOH PENGIRIM',
          gratitudeText: 'TERIMA KASIH',
          followText: 'FOLLOW @PFP',
        ),
      );
      addTearDown(large.dispose);
      expect(large.width, 1536);
      expect(large.height, 1536);

      for (final templateId in [
        '05_large_comet',
        '06_very_large_emerald',
        '07_very_large_diamond',
        '08_super_ruby_crown',
        '09_super_ruby_flourish',
      ]) {
        final page = await composer.prepareStandaloneGift(
          PrinterCardArtworkInput(
            templateId: templateId,
            avatarBytes: avatar,
            displayName: 'CONTOH PENGIRIM',
            gratitudeText: 'TERIMA KASIH',
            followText: 'FOLLOW @PFP',
          ),
        );
        expect(page.width, 1536);
        expect(page.height, 1536);
        page.dispose();
      }

      final dedication = await composer.prepareDedication(
        const PrinterDedicationArtworkInput(
          templateId: '10_dedication_large',
          headline: 'APRESIASI',
          message: 'Terima kasih atas dukunganmu.',
          recipientName: 'CONTOH PENGIRIM',
        ),
      );
      addTearDown(dedication.dispose);
      expect(dedication.width, 1536);
      expect(dedication.height, 1536);

      for (final templateId in [
        '11_dedication_very_large',
        '12_dedication_super',
      ]) {
        final page = await composer.prepareDedication(
          PrinterDedicationArtworkInput(
            templateId: templateId,
            headline: 'APRESIASI',
            message: 'Terima kasih atas dukunganmu.',
            recipientName: 'CONTOH PENGIRIM',
          ),
        );
        expect(page.width, 1536);
        expect(page.height, 1536);
        page.dispose();
      }
    },
  );

  test(
    'text that cannot fit into two lines is rejected rather than overlapped',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final composer = PrinterArtworkComposer(archive);
      await expectLater(
        composer.prepareDedication(
          PrinterDedicationArtworkInput(
            templateId: '10_dedication_large',
            headline: List.filled(600, 'X').join(),
            message: 'Pesan uji.',
            recipientName: 'PENERIMA',
          ),
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  testWidgets(
    'one SyntheticPrintJob hands its prepared raster to the existing Canvas stage',
    (tester) async {
      late PrinterStageImages images;
      late ui.Image artwork;

      // rootBundle, image codecs and rasterization use real asynchronous engine
      // replies. Keep those operations outside testWidgets' fake-async zone;
      // the frame pump itself remains under the normal widget-test clock.
      await tester.runAsync(() async {
        final archive = await RuntimeAssetArchive.load();
        images = await PrinterStageImages.load(archive);
        final composer = PrinterArtworkComposer(archive);
        final avatar = await _avatarFixture();
        artwork = await composer.prepareFreeSmallSheet(
          sheetTemplateId: 'T1',
          cards: [
            PrinterCardArtworkInput(
              templateId: '01_free_classic',
              avatarBytes: avatar,
              displayName: 'CONTOH PENGGUNA',
            ),
          ],
        );
      });

      addTearDown(images.dispose);
      addTearDown(artwork.dispose);

      final preparedFrame = PrinterStageFrame(
        crossbarRect: PrinterStageGeometry.crossbarRect,
        leftSliderRect: PrinterStageGeometry.leftSliderRect,
        rightSliderRect: PrinterStageGeometry.rightSliderRect,
        printHeadRect: PrinterStageGeometry.printHeadRect,
        preparedArtworkLayer: artwork,
      );
      var completed = 0;
      final job = SyntheticPrintJob(
        id: 'm2-artwork-composition-check',
        kind: SyntheticPrintJobKind.free,
        templateId: '01_free_classic',
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 320,
            height: 320,
            child: PrinterEngineCanvas(
              images: images,
              job: job,
              profile: PrintMotionProfile([
                MotionSegment(
                  phase: PrinterMotionPhase.verticalDescent,
                  start: Duration.zero,
                  duration: const Duration(milliseconds: 16),
                ),
              ]),
              resolveFrame: (_, __) => preparedFrame,
              onCompleted: () => completed++,
            ),
          ),
        ),
      );

      expect(find.byType(PrinterStage), findsOneWidget);
      final stage = tester.widget<PrinterStage>(find.byType(PrinterStage));
      expect(identical(stage.frame.preparedArtworkLayer, artwork), isTrue);

      await tester.pump(const Duration(milliseconds: 32));
      expect(completed, 1);
    },
  );
}
