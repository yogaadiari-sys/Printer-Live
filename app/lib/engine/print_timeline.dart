import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'synthetic_print_job.dart';

/// Shared phases and elapsed-time controller for the single Canvas motion path.
/// Task-specific durations and trajectories are prepared before each job starts.
enum PrinterMotionPhase {
  verticalDescent,
  horizontalScan,
  pauseBetweenSweeps,
  largePlusContinuation,
  dedication,
  returnToStandby,
  moveToPhotoStart,
  photoSweep,
  photoTurnaround,
  moveToNameStart,
  nameWrite,
  moveToFrameStart,
  frameWrite,
  paperFeed,
}

class MotionSegment {
  const MotionSegment({
    required this.phase,
    required this.start,
    required this.duration,
    this.passIndex,
    this.slotNumber,
    this.curve = Curves.linear,
  });

  final PrinterMotionPhase phase;
  final Duration start;
  final Duration duration;
  final int? passIndex;
  final int? slotNumber;
  final Curve curve;

  Duration get end => start + duration;
}

class PrintMotionProfile {
  PrintMotionProfile(Iterable<MotionSegment> segments)
    : segments = List<MotionSegment>.unmodifiable(segments) {
    _validate();
  }

  final List<MotionSegment> segments;

  Duration get totalDuration => segments.last.end;

  void _validate() {
    if (segments.isEmpty) {
      throw ArgumentError(
        'A motion profile must contain at least one segment.',
      );
    }
    if (segments.first.start != Duration.zero) {
      throw ArgumentError('The first motion segment must start at zero.');
    }

    var previousEnd = Duration.zero;
    for (final segment in segments) {
      if (segment.duration <= Duration.zero || segment.start.isNegative) {
        throw ArgumentError('Motion segment times must be positive.');
      }
      if (segment.start != previousEnd) {
        throw ArgumentError('Motion segments must be ordered and contiguous.');
      }
      previousEnd = segment.end;
    }
  }
}

class PrintTimelineFrame {
  const PrintTimelineFrame({
    required this.elapsed,
    required this.segment,
    required this.progress,
    required this.easedProgress,
    required this.completed,
  });

  final Duration elapsed;
  final MotionSegment? segment;
  final double progress;
  final double easedProgress;
  final bool completed;

  PrinterMotionPhase? get phase => segment?.phase;
  int? get passIndex => segment?.passIndex;
}

class PrintTimeline {
  const PrintTimeline(this.profile);

  final PrintMotionProfile profile;

  PrintTimelineFrame frameAt(Duration elapsed) {
    if (elapsed.isNegative) {
      throw ArgumentError.value(elapsed, 'elapsed', 'Cannot be negative.');
    }

    if (elapsed >= profile.totalDuration) {
      final last = profile.segments.last;
      return PrintTimelineFrame(
        elapsed: profile.totalDuration,
        segment: last,
        progress: 1,
        easedProgress: last.curve.transform(1),
        completed: true,
      );
    }

    for (final segment in profile.segments) {
      if (elapsed < segment.end) {
        final inside = elapsed - segment.start;
        final progress =
            inside.inMicroseconds / segment.duration.inMicroseconds;
        final normalized = progress.clamp(0.0, 1.0).toDouble();
        return PrintTimelineFrame(
          elapsed: elapsed,
          segment: segment,
          progress: normalized,
          easedProgress: segment.curve.transform(normalized),
          completed: false,
        );
      }
    }

    throw StateError('Timeline ended before its declared duration.');
  }
}

/// Owns one Ticker for its lifetime and reuses it for each synthetic M2 job.
class SingleTickerPrintController {
  SingleTickerPrintController({
    required TickerProvider vsync,
    required this.onFrame,
    this.onPhaseStarted,
    this.onCompleted,
  }) : _vsync = vsync;

  final TickerProvider _vsync;
  final ValueChanged<PrintTimelineFrame> onFrame;
  final ValueChanged<PrinterMotionPhase>? onPhaseStarted;
  final VoidCallback? onCompleted;

  late final Ticker _ticker = _vsync.createTicker(_handleTick);
  PrintTimeline? _timeline;
  SyntheticPrintJob? _activeJob;
  PrinterMotionPhase? _lastPhase;
  bool _disposed = false;

  bool get isRunning => _ticker.isActive;
  SyntheticPrintJob? get activeJob => _activeJob;

  void start({
    required SyntheticPrintJob job,
    required PrintMotionProfile profile,
  }) {
    if (_disposed) {
      throw StateError('Print controller has been disposed.');
    }
    if (_ticker.isActive) {
      throw StateError('The single print timeline is already active.');
    }

    _activeJob = job;
    _timeline = PrintTimeline(profile);
    _lastPhase = null;
    _emit(_timeline!.frameAt(Duration.zero));
    _ticker.start();
  }

  /// Stops the current synthetic job while retaining the same Ticker.
  ///
  /// This is used when the M2 test harness replaces its active job/profile.
  /// It does not create a second controller or reset any production queue.
  void stop() {
    if (_disposed) return;
    if (_ticker.isActive) {
      _ticker.stop(canceled: true);
    }
    _timeline = null;
    _activeJob = null;
    _lastPhase = null;
  }

  void _handleTick(Duration elapsed) {
    final timeline = _timeline;
    if (timeline == null || _disposed) return;

    final frame = timeline.frameAt(elapsed);
    _emit(frame);
    if (frame.completed) {
      _ticker.stop();
      onCompleted?.call();
    }
  }

  void _emit(PrintTimelineFrame frame) {
    final phase = frame.phase;
    if (phase != null && phase != _lastPhase) {
      _lastPhase = phase;
      onPhaseStarted?.call(phase);
    }
    onFrame(frame);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _ticker.dispose();
    _timeline = null;
    _activeJob = null;
    _lastPhase = null;
  }
}
