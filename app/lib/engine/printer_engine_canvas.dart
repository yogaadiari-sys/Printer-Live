import 'package:flutter/widgets.dart';

import 'print_timeline.dart';
import 'printer_stage.dart';
import 'synthetic_print_job.dart';
import 'task1_free_small_runtime.dart';

/// Converts a timeline frame into render inputs for the shared Canvas stage.
///
/// The resolver is deliberately supplied by the approved motion design. This
/// file contains no production path, travel, speed, acceleration or timing
/// values.
typedef PrinterStageFrameResolver = PrinterStageFrame Function(
  SyntheticPrintJob job,
  PrintTimelineFrame timelineFrame,
);

/// Connects one synthetic M2 job, the existing single timebase/Ticker and the
/// existing Canvas stage. A new job/profile reuses the same controller/Ticker.
class PrinterEngineCanvas extends StatefulWidget {
  const PrinterEngineCanvas({
    super.key,
    required this.images,
    required this.job,
    required this.profile,
    required this.resolveFrame,
    this.onPhaseStarted,
    this.onCompleted,
    this.onAwaitingNextCard,
    this.nextCardSignal = 0,
  });

  /// Connects the Task 1 profile and resolver to the existing single Canvas
  /// controller. The caller signals a ready next card by incrementing
  /// [nextCardSignal]; the current Ticker is resumed in place.
  factory PrinterEngineCanvas.task1FreeSmall({
    Key? key,
    required PrinterStageImages images,
    required SyntheticPrintJob job,
    required Task1FreeSmallRuntime runtime,
    ValueChanged<PrinterMotionPhase>? onPhaseStarted,
    VoidCallback? onCompleted,
    ValueChanged<int>? onAwaitingNextCard,
    int nextCardSignal = 0,
  }) {
    return PrinterEngineCanvas(
      key: key,
      images: images,
      job: job,
      profile: runtime.profile,
      resolveFrame: runtime.resolveFrame,
      onPhaseStarted: onPhaseStarted,
      onCompleted: onCompleted,
      onAwaitingNextCard: onAwaitingNextCard,
      nextCardSignal: nextCardSignal,
    );
  }

  final PrinterStageImages images;
  final SyntheticPrintJob job;
  final PrintMotionProfile profile;
  final PrinterStageFrameResolver resolveFrame;
  final ValueChanged<PrinterMotionPhase>? onPhaseStarted;
  final VoidCallback? onCompleted;
  final ValueChanged<int>? onAwaitingNextCard;

  /// Increment only after the caller has accepted the next expected card.
  final int nextCardSignal;

  @override
  State<PrinterEngineCanvas> createState() => _PrinterEngineCanvasState();
}

class _PrinterEngineCanvasState extends State<PrinterEngineCanvas>
    with SingleTickerProviderStateMixin {
  late final SingleTickerPrintController _controller;
  late PrinterStageFrame _stageFrame;
  PrintTimelineFrame? _lastTimelineFrame;
  bool _suppressFrameSetState = true;

  @override
  void initState() {
    super.initState();
    _stageFrame = _resolveInitialFrame();
    _controller = SingleTickerPrintController(
      vsync: this,
      onFrame: _handleFrame,
      onPhaseStarted: _handlePhaseStarted,
      onCompleted: _handleCompleted,
      onAwaitingNextCard: _handleAwaitingNextCard,
    );
    _startCurrentJob();
    _suppressFrameSetState = false;
  }

  PrinterStageFrame _resolveInitialFrame() => widget.resolveFrame(
    widget.job,
    PrintTimeline(widget.profile).frameAt(Duration.zero),
  );

  void _startCurrentJob() {
    _lastTimelineFrame = null;
    _controller.start(job: widget.job, profile: widget.profile);
  }

  void _handleFrame(PrintTimelineFrame timelineFrame) {
    _lastTimelineFrame = timelineFrame;
    final nextFrame = widget.resolveFrame(widget.job, timelineFrame);
    if (!mounted) return;
    if (_suppressFrameSetState) {
      _stageFrame = nextFrame;
      return;
    }
    if (identical(nextFrame, _stageFrame)) return;
    setState(() => _stageFrame = nextFrame);
  }

  void _handlePhaseStarted(PrinterMotionPhase phase) {
    if (mounted) widget.onPhaseStarted?.call(phase);
  }

  void _handleCompleted() {
    if (mounted) widget.onCompleted?.call();
  }

  void _handleAwaitingNextCard(int slotIndex) {
    if (mounted) widget.onAwaitingNextCard?.call(slotIndex);
  }

  @override
  void didUpdateWidget(covariant PrinterEngineCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);

    final jobOrProfileChanged =
        oldWidget.job != widget.job || oldWidget.profile != widget.profile;
    if (jobOrProfileChanged) {
      _suppressFrameSetState = true;
      try {
        _controller.stop();
        _stageFrame = _resolveInitialFrame();
        _startCurrentJob();
      } finally {
        _suppressFrameSetState = false;
      }
      return;
    }

    if (oldWidget.resolveFrame != widget.resolveFrame) {
      final lastFrame = _lastTimelineFrame;
      if (lastFrame != null) {
        _stageFrame = widget.resolveFrame(widget.job, lastFrame);
      }
    }

    if (oldWidget.nextCardSignal != widget.nextCardSignal &&
        _controller.isAwaitingNextCard) {
      _controller.resumeAfterNextCard();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      PrinterStage(images: widget.images, frame: _stageFrame);
}
