import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import 'synthetic_print_job.dart';

/// Motion phases shared by the single M2 timeline.
enum PrinterMotionPhase {
  verticalDescent,
  horizontalScan,
  pauseBetweenSweeps,
  largePlusContinuation,
  dedication,
  returnToStandby,
  artworkSweep,
  nameSweep,
  frameTrace,
  awaitingNextCard,
  cardTransfer,
  wholeSheetCurl,
}

enum PrintSweepDirection { leftToRight, rightToLeft }

enum MotionTargetRegion { artwork, name, frame }

class MotionSegment {
  const MotionSegment({
    required this.phase,
    required this.start,
    required this.duration,
    this.passIndex,
    this.cardIndex,
    this.slotIndex,
    this.fromSlotIndex,
    this.targetRegion,
    this.direction,
    this.curve = Curves.linear,
  });

  final PrinterMotionPhase phase;
  final Duration start;
  final Duration duration;
  final int? passIndex;
  final int? cardIndex;
  final int? slotIndex;
  final int? fromSlotIndex;
  final MotionTargetRegion? targetRegion;
  final PrintSweepDirection? direction;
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
  int? get cardIndex => segment?.cardIndex;
  int? get slotIndex => segment?.slotIndex;
  int? get fromSlotIndex => segment?.fromSlotIndex;
  MotionTargetRegion? get targetRegion => segment?.targetRegion;
  PrintSweepDirection? get direction => segment?.direction;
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

    var low = 0;
    var high = profile.segments.length - 1;
    while (low <= high) {
      final middle = (low + high) >> 1;
      final segment = profile.segments[middle];
      if (elapsed < segment.start) {
        high = middle - 1;
      } else if (elapsed >= segment.end) {
        low = middle + 1;
      } else {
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
    this.onAwaitingNextCard,
  }) : _vsync = vsync;

  final TickerProvider _vsync;
  final ValueChanged<PrintTimelineFrame> onFrame;
  final ValueChanged<PrinterMotionPhase>? onPhaseStarted;
  final VoidCallback? onCompleted;
  final ValueChanged<int>? onAwaitingNextCard;

  late final Ticker _ticker = _vsync.createTicker(_handleTick);
  PrintTimeline? _timeline;
  SyntheticPrintJob? _activeJob;
  PrinterMotionPhase? _lastPhase;
  Duration _timelineElapsedOffset = Duration.zero;
  int _nextAwaitingCardSegmentIndex = -1;
  bool _isAwaitingNextCard = false;
  bool _disposed = false;

  bool get isRunning => _ticker.isActive;
  bool get isAwaitingNextCard => _isAwaitingNextCard;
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
    _timelineElapsedOffset = Duration.zero;
    _nextAwaitingCardSegmentIndex = profile.segments.indexWhere(
      (segment) => segment.phase == PrinterMotionPhase.awaitingNextCard,
    );
    _isAwaitingNextCard = false;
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
    _timelineElapsedOffset = Duration.zero;
    _nextAwaitingCardSegmentIndex = -1;
    _isAwaitingNextCard = false;
  }

  /// Resumes the existing timeline after the caller confirms that the next
  /// card is ready. No new controller or Ticker is created.
  void resumeAfterNextCard() {
    if (_disposed) {
      throw StateError('Print controller has been disposed.');
    }
    if (!_isAwaitingNextCard || _ticker.isActive || _timeline == null) {
      throw StateError('The print timeline is not waiting for a next card.');
    }

    _isAwaitingNextCard = false;
    _lastPhase = null;
    // The waiting pose is exactly the following transfer's start pose.
    // Let the next Ticker frame emit that phase outside widget update/build.
    _ticker.start();
  }

  void _handleTick(Duration elapsed) {
    final timeline = _timeline;
    if (timeline == null || _disposed || _isAwaitingNextCard) return;

    final absoluteElapsed = _timelineElapsedOffset + elapsed;
    MotionSegment? waitSegment;
    if (_nextAwaitingCardSegmentIndex >= 0) {
      final candidate =
          timeline.profile.segments[_nextAwaitingCardSegmentIndex];
      if (candidate.start >= _timelineElapsedOffset &&
          candidate.start <= absoluteElapsed) {
        waitSegment = candidate;
        _nextAwaitingCardSegmentIndex = timeline.profile.segments.indexWhere(
          (segment) =>
              segment.phase == PrinterMotionPhase.awaitingNextCard &&
              segment.start > candidate.start,
        );
      }
    }

    if (waitSegment != null) {
      _ticker.stop(canceled: true);
      _timelineElapsedOffset = waitSegment.end;
      _isAwaitingNextCard = true;
      _emit(timeline.frameAt(waitSegment.start));
      final nextSlot = waitSegment.slotIndex;
      if (nextSlot == null) {
        throw StateError('Next-card wait is missing its slot index.');
      }
      onAwaitingNextCard?.call(nextSlot);
      return;
    }

    final frame = timeline.frameAt(absoluteElapsed);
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
    _timelineElapsedOffset = Duration.zero;
    _nextAwaitingCardSegmentIndex = -1;
    _isAwaitingNextCard = false;
  }
}
