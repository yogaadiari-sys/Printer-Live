import 'package:flutter/widgets.dart';

import 'print_timeline.dart';
import 'printer_stage.dart';
import 'synthetic_print_job.dart';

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
  });

  final PrinterStageImages images;
  final SyntheticPrintJob job;
  final PrintMotionProfile profile;
  final PrinterStageFrameResolver resolveFrame;
  final ValueChanged<PrinterMotionPhase>? onPhaseStarted;
  final VoidCallback? onCompleted;

  @override
  State<PrinterEngineCanvas> createState() => _PrinterEngineCanvasState();
}

class _PrinterEngineCanvasState extends State<PrinterEngineCanvas>
    with SingleTickerProviderStateMixin {
  late final SingleTickerPrintController _controller;
  late PrinterStageFrame _stageFrame;
  PrintTimelineFrame? _lastTimelineFrame;
  bool _suppressFrameSetState = true;
  int _jobGeneration = 0;

  @override
  void initState() {
    super.initState();
    _stageFrame = _resolveInitialFrame();
    _controller = SingleTickerPrintController(
      vsync: this,
      onFrame: _handleFrame,
      onPhaseStarted: _handlePhaseStarted,
      onCompleted: _handleCompleted,
    );
    _startCurrentJob();
    _suppressFrameSetState = false;
  }

  PrinterStageFrame _resolveInitialFrame() => widget.resolveFrame(
    widget.job,
    PrintTimeline(widget.profile).frameAt(Duration.zero),
  );

  void _startCurrentJob() {
    _jobGeneration++;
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
    if (!mounted) return;
    if (!_suppressFrameSetState) {
      widget.onPhaseStarted?.call(phase);
      return;
    }

    // Starting/replacing an engine from initState/didUpdateWidget can happen
    // while an ancestor is still building. Defer only that initial phase
    // notification; the existing controller and Ticker remain unchanged.
    final generation = _jobGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _jobGeneration) return;
      widget.onPhaseStarted?.call(phase);
    });
  }

  void _handleCompleted() {
    if (mounted) widget.onCompleted?.call();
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
