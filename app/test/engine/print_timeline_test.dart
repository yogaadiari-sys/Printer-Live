import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/print_timeline.dart';

void main() {
  group('PrintTimeline', () {
    // These are deterministic test fixtures, not approved production timings.
    final profile = PrintMotionProfile([
      MotionSegment(
        phase: PrinterMotionPhase.verticalDescent,
        start: Duration.zero,
        duration: Duration(seconds: 1),
      ),
      MotionSegment(
        phase: PrinterMotionPhase.horizontalScan,
        start: Duration(seconds: 1),
        duration: Duration(seconds: 2),
        passIndex: 0,
      ),
      MotionSegment(
        phase: PrinterMotionPhase.returnToStandby,
        start: Duration(seconds: 3),
        duration: Duration(seconds: 1),
      ),
    ]);

    test('computes progress from elapsed time, not frame count', () {
      final frame = PrintTimeline(profile).frameAt(
        const Duration(seconds: 2),
      );

      expect(frame.phase, PrinterMotionPhase.horizontalScan);
      expect(frame.passIndex, 0);
      expect(frame.progress, 0.5);
      expect(frame.easedProgress, 0.5);
      expect(frame.completed, isFalse);
    });

    test('completes at the end of its final segment', () {
      final frame = PrintTimeline(profile).frameAt(
        const Duration(seconds: 4),
      );

      expect(frame.phase, PrinterMotionPhase.returnToStandby);
      expect(frame.progress, 1);
      expect(frame.completed, isTrue);
    });

    test('rejects a profile with unapproved implicit gaps', () {
      expect(
        () => PrintMotionProfile([
          MotionSegment(
            phase: PrinterMotionPhase.verticalDescent,
            start: Duration.zero,
            duration: const Duration(seconds: 1),
          ),
          MotionSegment(
            phase: PrinterMotionPhase.horizontalScan,
            start: const Duration(seconds: 2),
            duration: const Duration(seconds: 1),
          ),
        ]),
        throwsArgumentError,
      );
    });

    test('rejects overlapping segments', () {
      expect(
        () => PrintMotionProfile([
          MotionSegment(
            phase: PrinterMotionPhase.verticalDescent,
            start: Duration.zero,
            duration: const Duration(seconds: 2),
          ),
          MotionSegment(
            phase: PrinterMotionPhase.horizontalScan,
            start: const Duration(seconds: 1),
            duration: const Duration(seconds: 1),
          ),
        ]),
        throwsArgumentError,
      );
    });
  });
}
