import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/print_timeline.dart';
import 'package:pfp_printer_app/engine/printer_artwork_composer.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';
import 'package:pfp_printer_app/engine/synthetic_print_job.dart';
import 'package:pfp_printer_app/engine/task1_free_small_runtime.dart';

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
    const ui.Rect.fromLTWH(0, 0, 128, 128),
    ui.Paint()..color = const ui.Color(0xFFB7D4E4),
  );
  canvas.drawCircle(
    const ui.Offset(64, 48),
    27,
    ui.Paint()..color = const ui.Color(0xFFC68F6F),
  );
  canvas.drawOval(
    const ui.Rect.fromLTWH(25, 73, 78, 66),
    ui.Paint()..color = const ui.Color(0xFF315B79),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(128, 128);
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('Could not encode avatar fixture.');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
  }
}

Future<ui.Image> _emptyArtwork() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0x00000000), ui.BlendMode.src);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(1536, 1536);
  } finally {
    picture.dispose();
  }
}

PrinterFreeSmallSlotGeometry _slotGeometry(int slotIndex, double left) {
  const source = ui.Rect.fromLTRB(70, 70, 1130, 1130);
  final quad = <ui.Offset>[
    ui.Offset(left, 270),
    ui.Offset(left + 400, 270),
    ui.Offset(left + 400, 600),
    ui.Offset(left, 600),
  ];
  return PrinterFreeSmallSlotGeometry(
    slotIndex: slotIndex,
    transform: PrinterProjectiveTransform.fromRectToQuad(source, quad),
    targetQuad: quad,
    frameRect: const ui.Rect.fromLTWH(70, 70, 1060, 1060),
    scanRect: const ui.Rect.fromLTRB(100, 100, 1100, 900),
    nameRect: const ui.Rect.fromLTRB(200, 910, 1000, 1080),
    frameStrokeWidth: 8,
    innerAccentWidth: 3.8,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Task1FreeSmallMotionProfile', () {
    test(
      'runs five alternating artwork passes, then name and frame per card',
      () {
        final profile = Task1FreeSmallMotionProfile.build([2, 0, 3, 1]);
        final sweeps = profile.segments
            .where((segment) => segment.phase == PrinterMotionPhase.artworkSweep)
            .toList();

        expect(sweeps, hasLength(20));
        for (var cardIndex = 0; cardIndex < 4; cardIndex++) {
          final cardSweeps = sweeps
              .where((segment) => segment.cardIndex == cardIndex)
              .toList();
          expect(cardSweeps, hasLength(5));
          expect(
            cardSweeps.every(
              (segment) => segment.slotIndex == [2, 0, 3, 1][cardIndex],
            ),
            isTrue,
          );
          expect(
            cardSweeps.map((segment) => segment.direction).toList(),
            Task1FreeSmallMotionProfile.artworkDirections,
          );

          final cardSegments = profile.segments
              .where((segment) => segment.cardIndex == cardIndex)
              .toList();
          final artworkIndex = cardSegments.indexWhere(
            (segment) => segment.phase == PrinterMotionPhase.artworkSweep,
          );
          final nameIndex = cardSegments.indexWhere(
            (segment) => segment.phase == PrinterMotionPhase.nameSweep,
          );
          final frameIndex = cardSegments.indexWhere(
            (segment) => segment.phase == PrinterMotionPhase.frameTrace,
          );
          expect(artworkIndex, lessThan(nameIndex));
          expect(nameIndex, lessThan(frameIndex));
        }
      },
    );

    test('waits for a next-card event and returns before one global curl', () {
      final order = [2, 0, 3, 1];
      final profile = Task1FreeSmallMotionProfile.build(order);
      final waits = profile.segments
          .where(
            (segment) =>
                segment.phase == PrinterMotionPhase.awaitingNextCard,
          )
          .toList();

      expect(waits, hasLength(3));
      for (var index = 0; index < waits.length; index++) {
        expect(waits[index].cardIndex, index + 1);
        expect(waits[index].slotIndex, order[index + 1]);
        expect(waits[index].fromSlotIndex, order[index]);
        expect(waits[index].duration, const Duration(microseconds: 1));
      }

      final returns = profile.segments
          .where(
            (segment) => segment.phase == PrinterMotionPhase.returnToStandby,
          )
          .toList();
      expect(returns, hasLength(2));
      expect(returns.map((segment) => segment.passIndex).toList(), [0, 1]);

      final curlSegments = profile.segments
          .where(
            (segment) => segment.phase == PrinterMotionPhase.wholeSheetCurl,
          )
          .toList();
      expect(curlSegments, hasLength(1));
      expect(curlSegments.single, same(profile.segments.last));
      expect(
        profile.segments.last.start,
        returns.last.end,
      );
    });

    test('rejects empty, duplicate and negative slot orders', () {
      expect(
        () => Task1FreeSmallMotionProfile.build([]),
        throwsArgumentError,
      );
      expect(
        () => Task1FreeSmallMotionProfile.build([0, 0]),
        throwsArgumentError,
      );
      expect(
        () => Task1FreeSmallMotionProfile.build([-1]),
        throwsArgumentError,
      );
      expect(
        () => Task1FreeSmallMotionProfile.shuffledSlotOrder(0),
        throwsArgumentError,
      );
    });
  });

  test('prepares a real T1 sheet with V3 slot geometry', () async {
    await _loadFonts();
    final archive = await RuntimeAssetArchive.load();
    final composer = PrinterArtworkComposer(archive);
    final avatarBytes = await _avatarFixture();
    final sheet = await composer.prepareFreeSmallSheetWithGeometry(
      sheetTemplateId: 'T1',
      cards: [
        for (var index = 0; index < 4; index++)
          PrinterCardArtworkInput(
            templateId: '01_free_classic',
            avatarBytes: avatarBytes,
            displayName: 'TEST USER ${index + 1}',
          ),
      ],
    );

    try {
      expect(sheet.expectedSlotCount, 4);
      expect(sheet.slots, hasLength(4));
      for (var index = 0; index < sheet.slots.length; index++) {
        final slot = sheet.slots[index];
        expect(slot.slotIndex, index);
        expect(slot.frameRect.isEmpty, isFalse);
        expect(slot.scanRect.isEmpty, isFalse);
        expect(slot.nameRect.isEmpty, isFalse);
        expect(slot.projectedCardPath.getBounds().isEmpty, isFalse);
        expect(
          slot.projectRectPath(slot.scanRect).getBounds().isEmpty,
          isFalse,
        );
      }
    } finally {
      sheet.dispose();
    }
  });

  group('Task1FreeSmallFrameResolver', () {
    test(
      'uses one raster and gates lamp, reveal and curl by timeline phase',
      () async {
        final artwork = await _emptyArtwork();
        final sheet = PreparedFreeSmallSheet(
          artwork: artwork,
          expectedSlotCount: 1,
          slots: [_slotGeometry(0, 420)],
        );
        final runtime = Task1FreeSmallRuntime(
          sheet: sheet,
          slotOrder: const [0],
        );
        const job = SyntheticPrintJob(
          id: 'task1-runtime-test',
          kind: SyntheticPrintJobKind.free,
          templateId: '01_free_classic',
        );
        final timeline = PrintTimeline(runtime.profile);

        try {
          final approachSegment = runtime.profile.segments.first;
          final approachFrame = timeline.frameAt(
            approachSegment.start +
                Duration(
                  microseconds: approachSegment.duration.inMicroseconds ~/ 2,
                ),
          );
          final approachStage = runtime.resolveFrame(job, approachFrame);
          expect(approachStage.lampEnabled, isFalse);
          expect(
            approachStage.crossbarRect.width,
            greaterThan(PrinterStageGeometry.crossbarRect.width),
          );

          final firstSweep = runtime.profile.segments.firstWhere(
            (segment) => segment.phase == PrinterMotionPhase.artworkSweep,
          );
          final sweepFrame = timeline.frameAt(
            firstSweep.start +
                Duration(microseconds: firstSweep.duration.inMicroseconds ~/ 2),
          );
          final sweepStage = runtime.resolveFrame(job, sweepFrame);
          expect(identical(sweepStage.preparedArtworkLayer, artwork), isTrue);
          expect(sweepStage.lampEnabled, isTrue);
          expect(sweepStage.revealClip, isNotNull);
          expect(sweepStage.revealClip!.getBounds().isEmpty, isFalse);

          final nameSegment = runtime.profile.segments.firstWhere(
            (segment) => segment.phase == PrinterMotionPhase.nameSweep,
          );
          final nameFrame = timeline.frameAt(
            nameSegment.start +
                Duration(microseconds: nameSegment.duration.inMicroseconds ~/ 2),
          );
          expect(runtime.resolveFrame(job, nameFrame).lampEnabled, isTrue);

          final frameSegment = runtime.profile.segments.firstWhere(
            (segment) => segment.phase == PrinterMotionPhase.frameTrace,
          );
          final frameFrame = timeline.frameAt(
            frameSegment.start +
                Duration(microseconds: frameSegment.duration.inMicroseconds ~/ 2),
          );
          expect(runtime.resolveFrame(job, frameFrame).lampEnabled, isTrue);

          final returnSegment = runtime.profile.segments.firstWhere(
            (segment) => segment.phase == PrinterMotionPhase.returnToStandby,
          );
          final returnFrame = timeline.frameAt(
            returnSegment.start +
                Duration(
                  microseconds: returnSegment.duration.inMicroseconds ~/ 2,
                ),
          );
          expect(runtime.resolveFrame(job, returnFrame).lampEnabled, isFalse);

          final curlSegment = runtime.profile.segments.last;
          final curlFrame = timeline.frameAt(
            curlSegment.start +
                Duration(microseconds: curlSegment.duration.inMicroseconds ~/ 2),
          );
          final curlStage = runtime.resolveFrame(job, curlFrame);
          expect(curlStage.lampEnabled, isFalse);
          expect(curlStage.revealClip, isNull);
          expect(curlStage.artworkToCurlProgress, greaterThan(0));
        } finally {
          sheet.dispose();
        }
      },
    );

    test(
      'does not allow return or curl while a physical slot is unfilled',
      () async {
        final artwork = await _emptyArtwork();
        final sheet = PreparedFreeSmallSheet(
          artwork: artwork,
          expectedSlotCount: 2,
          slots: [_slotGeometry(0, 420)],
        );
        try {
          expect(
            () => Task1FreeSmallRuntime(
              sheet: sheet,
              slotOrder: const [0],
            ),
            throwsArgumentError,
          );
        } finally {
          sheet.dispose();
        }
      },
    );
  });
}
