import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer/pfp_printer.dart' show GiftTier;
import 'package:pfp_printer_app/engine/print_timeline.dart';
import 'package:pfp_printer_app/engine/printer_engine_canvas.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/synthetic_print_job.dart';

Future<ui.Image> _makeImage(int colorValue) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(ui.Color(colorValue), ui.BlendMode.src);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(2, 2);
  } finally {
    picture.dispose();
  }
}

Future<PrinterStageImages> _makeStageImages() async => PrinterStageImages(
  background: await _makeImage(0xFFFFFFFF),
  crossbar: await _makeImage(0xFF000000),
  leftSlider: await _makeImage(0xFF111111),
  rightSlider: await _makeImage(0xFF222222),
  printHead: await _makeImage(0xFF333333),
);

PrintMotionProfile _testOnlyProfile(PrinterMotionPhase phase) =>
    PrintMotionProfile([
      MotionSegment(
        phase: phase,
        start: Duration.zero,
        duration: const Duration(milliseconds: 100),
      ),
    ]);

class _PhaseCallbackHost extends StatefulWidget {
  const _PhaseCallbackHost({super.key, required this.images});

  final PrinterStageImages images;

  @override
  State<_PhaseCallbackHost> createState() => _PhaseCallbackHostState();
}

class _PhaseCallbackHostState extends State<_PhaseCallbackHost> {
  late final PrintMotionProfile _profile = _testOnlyProfile(
    PrinterMotionPhase.horizontalScan,
  );

  int phaseCallbacks = 0;

  @override
  Widget build(BuildContext context) {
    const job = SyntheticPrintJob(
      id: 'phase-callback-regression',
      kind: SyntheticPrintJobKind.free,
      templateId: '01_free_classic',
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 300,
        height: 300,
        child: PrinterEngineCanvas(
          images: widget.images,
          job: job,
          profile: _profile,
          resolveFrame: (_, __) => const PrinterStageFrame.standby(),
          onPhaseStarted: (_) {
            setState(() => phaseCallbacks++);
          },
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'initial phase callback does not setState during the ancestor build',
    (tester) async {
      final images = await _makeStageImages();
      addTearDown(images.dispose);

      final hostKey = GlobalKey<_PhaseCallbackHostState>();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: _PhaseCallbackHost(key: hostKey, images: images),
        ),
      );

      expect(tester.takeException(), isNull);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(hostKey.currentState!.phaseCallbacks, 1);
    },
  );

  testWidgets(
    'one Canvas stage and one ticker are reused for successive synthetic jobs',
    (tester) async {
      final images = await _makeStageImages();
      addTearDown(images.dispose);

      var completedJobs = 0;
      var resolvedFrames = 0;

      PrinterStageFrame resolveFrame(
        SyntheticPrintJob job,
        PrintTimelineFrame frame,
      ) {
        resolvedFrames++;
        return const PrinterStageFrame.standby();
      }

      Widget buildEngine({
        required SyntheticPrintJob job,
        required PrintMotionProfile profile,
      }) => Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 300,
          height: 300,
          child: PrinterEngineCanvas(
            images: images,
            job: job,
            profile: profile,
            resolveFrame: resolveFrame,
            onCompleted: () => completedJobs++,
          ),
        ),
      );

      const freeJob = SyntheticPrintJob(
        id: 'synthetic-free',
        kind: SyntheticPrintJobKind.free,
        templateId: '01_free_classic',
      );
      const giftJob = SyntheticPrintJob(
        id: 'synthetic-gift-large',
        kind: SyntheticPrintJobKind.gift,
        templateId: '04_large_spotlight',
        giftTier: GiftTier.large,
      );

      await tester.pumpWidget(
        buildEngine(
          job: freeJob,
          profile: _testOnlyProfile(PrinterMotionPhase.horizontalScan),
        ),
      );
      expect(find.byType(PrinterStage), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 120));
      expect(completedJobs, 1);

      await tester.pumpWidget(
        buildEngine(
          job: giftJob,
          profile: _testOnlyProfile(PrinterMotionPhase.largePlusContinuation),
        ),
      );
      expect(find.byType(PrinterStage), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 120));
      expect(completedJobs, 2);
      expect(resolvedFrames, greaterThan(4));
      expect(find.byType(PrinterStage), findsOneWidget);
    },
  );
}
