import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';

import 'print_timeline.dart';
import 'printer_artwork_composer.dart';
import 'printer_stage.dart';
import 'synthetic_print_job.dart';

/// Initial motion calibration for the reference printer mechanism.
/// These are elapsed-time values, not GIF frame counts.
class Task1FreeSmallMotionDurations {
  const Task1FreeSmallMotionDurations({
    this.approach = const Duration(milliseconds: 350),
    this.artworkSweep = const Duration(milliseconds: 430),
    this.verticalStep = const Duration(milliseconds: 120),
    this.namePosition = const Duration(milliseconds: 180),
    this.nameSweep = const Duration(milliseconds: 420),
    this.framePosition = const Duration(milliseconds: 150),
    this.frameTrace = const Duration(milliseconds: 300),
    this.cardTransfer = const Duration(milliseconds: 380),
    this.returnLift = const Duration(milliseconds: 560),
    this.returnCenter = const Duration(milliseconds: 300),
    this.wholeSheetCurl = const Duration(milliseconds: 1500),
  });

  final Duration approach;
  final Duration artworkSweep;
  final Duration verticalStep;
  final Duration namePosition;
  final Duration nameSweep;
  final Duration framePosition;
  final Duration frameTrace;
  final Duration cardTransfer;
  final Duration returnLift;
  final Duration returnCenter;
  final Duration wholeSheetCurl;

  void validate() {
    final values = <Duration>[
      approach,
      artworkSweep,
      verticalStep,
      namePosition,
      nameSweep,
      framePosition,
      frameTrace,
      cardTransfer,
      returnLift,
      returnCenter,
      wholeSheetCurl,
    ];
    if (values.any((value) => value <= Duration.zero)) {
      throw ArgumentError('Task 1 motion durations must all be positive.');
    }
  }
}

/// Builds the single Free/Small sheet timeline. Between completed cards it
/// inserts an event boundary: the same Ticker pauses until the next card is
/// ready, then continues from the following segment.
class Task1FreeSmallMotionProfile {
  static const int artworkSweepCount = 5;
  static const List<PrintSweepDirection> artworkDirections = [
    PrintSweepDirection.leftToRight,
    PrintSweepDirection.rightToLeft,
    PrintSweepDirection.leftToRight,
    PrintSweepDirection.rightToLeft,
    PrintSweepDirection.leftToRight,
  ];

  static PrintMotionProfile build(
    List<int> slotOrder, {
    Task1FreeSmallMotionDurations durations =
        const Task1FreeSmallMotionDurations(),
  }) {
    durations.validate();
    if (slotOrder.isEmpty) {
      throw ArgumentError('A Task 1 sheet must contain at least one slot.');
    }
    final seen = <int>{};
    for (final slot in slotOrder) {
      if (slot < 0 || !seen.add(slot)) {
        throw ArgumentError(
          'Slot order must contain unique non-negative indices.',
        );
      }
    }

    final segments = <MotionSegment>[];
    var cursor = Duration.zero;

    void add(
      PrinterMotionPhase phase,
      Duration duration, {
      required int cardIndex,
      required int slotIndex,
      int? fromSlotIndex,
      int? passIndex,
      MotionTargetRegion? targetRegion,
      PrintSweepDirection? direction,
      Curve curve = Curves.linear,
    }) {
      if (duration <= Duration.zero) {
        throw ArgumentError('A motion segment cannot have zero duration.');
      }
      segments.add(
        MotionSegment(
          phase: phase,
          start: cursor,
          duration: duration,
          cardIndex: cardIndex,
          slotIndex: slotIndex,
          fromSlotIndex: fromSlotIndex,
          passIndex: passIndex,
          targetRegion: targetRegion,
          direction: direction,
          curve: curve,
        ),
      );
      cursor += duration;
    }

    for (var cardIndex = 0; cardIndex < slotOrder.length; cardIndex++) {
      final slotIndex = slotOrder[cardIndex];
      if (cardIndex == 0) {
        add(
          PrinterMotionPhase.verticalDescent,
          durations.approach,
          cardIndex: cardIndex,
          slotIndex: slotIndex,
          passIndex: 0,
          targetRegion: MotionTargetRegion.artwork,
          direction: artworkDirections.first,
          curve: Curves.easeInOutCubic,
        );
      } else {
        final previousSlot = slotOrder[cardIndex - 1];
        add(
          PrinterMotionPhase.cardTransfer,
          durations.cardTransfer,
          cardIndex: cardIndex,
          slotIndex: slotIndex,
          fromSlotIndex: previousSlot,
          targetRegion: MotionTargetRegion.artwork,
          passIndex: 0,
          direction: artworkDirections.first,
          curve: Curves.easeInOutCubic,
        );
      }

      for (var pass = 0; pass < artworkSweepCount; pass++) {
        final direction = artworkDirections[pass];
        if (pass > 0) {
          add(
            PrinterMotionPhase.verticalDescent,
            durations.verticalStep,
            cardIndex: cardIndex,
            slotIndex: slotIndex,
            passIndex: pass,
            targetRegion: MotionTargetRegion.artwork,
            direction: direction,
            curve: Curves.easeInOutCubic,
          );
        }
        add(
          PrinterMotionPhase.artworkSweep,
          durations.artworkSweep,
          cardIndex: cardIndex,
          slotIndex: slotIndex,
          passIndex: pass,
          targetRegion: MotionTargetRegion.artwork,
          direction: direction,
          curve: Curves.easeInOutSine,
        );
      }

      add(
        PrinterMotionPhase.verticalDescent,
        durations.namePosition,
        cardIndex: cardIndex,
        slotIndex: slotIndex,
        targetRegion: MotionTargetRegion.name,
        curve: Curves.easeInOutCubic,
      );
      add(
        PrinterMotionPhase.nameSweep,
        durations.nameSweep,
        cardIndex: cardIndex,
        slotIndex: slotIndex,
        targetRegion: MotionTargetRegion.name,
        direction: PrintSweepDirection.leftToRight,
        curve: Curves.linear,
      );
      add(
        PrinterMotionPhase.verticalDescent,
        durations.framePosition,
        cardIndex: cardIndex,
        slotIndex: slotIndex,
        targetRegion: MotionTargetRegion.frame,
        curve: Curves.easeInOutCubic,
      );
      add(
        PrinterMotionPhase.frameTrace,
        durations.frameTrace,
        cardIndex: cardIndex,
        slotIndex: slotIndex,
        targetRegion: MotionTargetRegion.frame,
        curve: Curves.linear,
      );

      if (cardIndex < slotOrder.length - 1) {
        add(
          PrinterMotionPhase.awaitingNextCard,
          const Duration(microseconds: 1),
          cardIndex: cardIndex + 1,
          slotIndex: slotOrder[cardIndex + 1],
          fromSlotIndex: slotIndex,
          targetRegion: MotionTargetRegion.artwork,
        );
      }
    }

    final lastSlot = slotOrder.last;
    add(
      PrinterMotionPhase.returnToStandby,
      durations.returnLift,
      cardIndex: slotOrder.length,
      slotIndex: lastSlot,
      fromSlotIndex: lastSlot,
      passIndex: 0,
      curve: Curves.easeInOutCubic,
    );
    add(
      PrinterMotionPhase.returnToStandby,
      durations.returnCenter,
      cardIndex: slotOrder.length,
      slotIndex: lastSlot,
      fromSlotIndex: lastSlot,
      passIndex: 1,
      curve: Curves.easeInOutCubic,
    );
    add(
      PrinterMotionPhase.wholeSheetCurl,
      durations.wholeSheetCurl,
      cardIndex: slotOrder.length,
      slotIndex: lastSlot,
      curve: Curves.easeInOutCubic,
    );

    return PrintMotionProfile(segments);
  }

  /// Picks each physical slot exactly once. Pass a seeded Random in tests
  /// when a deterministic ordering is needed.
  static List<int> shuffledSlotOrder(int slotCount, {math.Random? random}) {
    if (slotCount <= 0) {
      throw ArgumentError.value(slotCount, 'slotCount');
    }
    final result = List<int>.generate(slotCount, (index) => index);
    result.shuffle(random);
    return List<int>.unmodifiable(result);
  }
}

/// Task 1 Free/Small runtime input. A runtime is only valid for a completely
/// filled sheet; partial sheets must wait for the missing card before curling.
class Task1FreeSmallRuntime {
  Task1FreeSmallRuntime({
    required this.sheet,
    required List<int> slotOrder,
    this.durations = const Task1FreeSmallMotionDurations(),
  }) : slotOrder = List<int>.unmodifiable(slotOrder),
       profile = Task1FreeSmallMotionProfile.build(
         slotOrder,
         durations: durations,
       ),
       _resolver = Task1FreeSmallFrameResolver(
         sheet: sheet,
         slotOrder: slotOrder,
       ) {
    if (sheet.slots.length != sheet.expectedSlotCount ||
        slotOrder.length != sheet.expectedSlotCount) {
      throw ArgumentError(
        'Task 1 cannot return or curl before every physical slot is filled.',
      );
    }
    final expected = List<int>.generate(
      sheet.expectedSlotCount,
      (index) => index,
    );
    if (slotOrder.toSet().length != expected.length ||
        !slotOrder.toSet().containsAll(expected)) {
      throw ArgumentError(
        'Slot order must be a permutation of the full sheet.',
      );
    }
  }

  final PreparedFreeSmallSheet sheet;
  final List<int> slotOrder;
  final Task1FreeSmallMotionDurations durations;
  final PrintMotionProfile profile;
  final Task1FreeSmallFrameResolver _resolver;

  PrinterStageFrame resolveFrame(
    SyntheticPrintJob job,
    PrintTimelineFrame timelineFrame,
  ) {
    if (!job.isSynthetic) {
      throw ArgumentError('Task 1 M2 runtime accepts synthetic jobs only.');
    }
    return _resolver.resolve(timelineFrame);
  }
}

/// Stateless per-frame resolver. It reads only the current timeline frame,
/// the immutable precomposed sheet, and the approved geometry.
class Task1FreeSmallFrameResolver {
  Task1FreeSmallFrameResolver({
    required this.sheet,
    required List<int> slotOrder,
  }) : slotOrder = List<int>.unmodifiable(slotOrder) {
    if (slotOrder.isEmpty ||
        slotOrder.length != sheet.slots.length ||
        slotOrder.toSet().length != slotOrder.length ||
        !slotOrder.toSet().containsAll(
          List<int>.generate(slotOrder.length, (index) => index),
        )) {
      throw ArgumentError('Resolver requires a complete physical slot order.');
    }
  }

  static const double _standbyY = 235.5;
  static const double _standbyHeadCenterX = 767.5;
  static const double _leftSliderCenterStandbyX = 163.5;
  static const double _rightSliderCenterStandbyX = 1373.0;

  // Measured from the static background rails and anchored to the approved
  // standby slider centers above. These are not motion-study JSON values.
  static const double _leftRailDxPerDy = -0.205;
  static const double _rightRailDxPerDy = 0.205;

  static const double _headAnchorCenterX = 97.3;
  static const double _headAnchorY = 35.8;

  final PreparedFreeSmallSheet sheet;
  final List<int> slotOrder;

  PrinterStageFrame resolve(PrintTimelineFrame frame) {
    final phase = frame.phase;
    if (phase == null) {
      throw StateError('Task 1 timeline frame has no active phase.');
    }

    final pose = _resolvePose(frame);
    final mechanism = _mechanismRects(pose);
    final isPrinting = phase == PrinterMotionPhase.artworkSweep ||
        phase == PrinterMotionPhase.nameSweep ||
        phase == PrinterMotionPhase.frameTrace;
    final isCurl = phase == PrinterMotionPhase.wholeSheetCurl;

    return PrinterStageFrame(
      crossbarRect: mechanism.crossbarRect,
      leftSliderRect: mechanism.leftSliderRect,
      rightSliderRect: mechanism.rightSliderRect,
      printHeadRect: mechanism.printHeadRect,
      preparedArtworkLayer: sheet.artwork,
      artworkToCurlProgress: isCurl ? frame.easedProgress : 0,
      revealClip: isCurl ? null : _resolveRevealClip(frame),
      lampEnabled: isPrinting,
      lampGlowRect: isPrinting ? mechanism.lampGlowRect : null,
    );
  }

  _PrintheadPose _resolvePose(PrintTimelineFrame frame) {
    final phase = frame.phase!;
    switch (phase) {
      case PrinterMotionPhase.artworkSweep:
        return _artworkSweepPose(
          _slot(frame.slotIndex!),
          frame.passIndex ?? 0,
          frame.direction ?? PrintSweepDirection.leftToRight,
          frame.easedProgress,
        );
      case PrinterMotionPhase.nameSweep:
        return _nameSweepPose(_slot(frame.slotIndex!), frame.progress);
      case PrinterMotionPhase.frameTrace:
        return _frameTracePose(_slot(frame.slotIndex!), frame.easedProgress);
      case PrinterMotionPhase.awaitingNextCard:
        return _frameTracePose(_slot(frame.fromSlotIndex!), 1);
      case PrinterMotionPhase.cardTransfer:
        return _interpolatePose(
          _frameTracePose(_slot(frame.fromSlotIndex!), 1),
          _artworkStartPose(_slot(frame.slotIndex!), 0),
          frame.easedProgress,
        );
      case PrinterMotionPhase.verticalDescent:
        return _positioningPose(_slot(frame.slotIndex!), frame);
      case PrinterMotionPhase.returnToStandby:
        return _returnPose(frame);
      case PrinterMotionPhase.wholeSheetCurl:
        return const _PrintheadPose(
          headCenter: ui.Offset(_standbyHeadCenterX, _standbyY),
          crossbarY: _standbyY,
        );
      default:
        return const _PrintheadPose(
          headCenter: ui.Offset(_standbyHeadCenterX, _standbyY),
          crossbarY: _standbyY,
        );
    }
  }

  _PrintheadPose _positioningPose(
    PrinterFreeSmallSlotGeometry geometry,
    PrintTimelineFrame frame,
  ) {
    final targetRegion = frame.targetRegion ?? MotionTargetRegion.artwork;
    late final _PrintheadPose from;
    late final _PrintheadPose to;

    switch (targetRegion) {
      case MotionTargetRegion.artwork:
        final pass = (frame.passIndex ?? 0).clamp(0, 4).toInt();
        to = _artworkStartPose(geometry, pass);
        from = pass > 0
            ? _artworkEndPose(geometry, pass - 1)
            : const _PrintheadPose(
                headCenter: ui.Offset(_standbyHeadCenterX, _standbyY),
                crossbarY: _standbyY,
              );
        break;
      case MotionTargetRegion.name:
        from = _artworkEndPose(geometry, 4);
        to = _nameStartPose(geometry);
        break;
      case MotionTargetRegion.frame:
        from = _nameEndPose(geometry);
        to = _frameStartPose(geometry);
        break;
    }
    return _interpolatePose(from, to, frame.easedProgress);
  }

  _PrintheadPose _returnPose(PrintTimelineFrame frame) {
    final geometry = _slot(frame.fromSlotIndex ?? frame.slotIndex!);
    final lastFramePose = _frameTracePose(geometry, 1);
    if (frame.passIndex == 0) {
      final target = _PrintheadPose(
        headCenter: ui.Offset(lastFramePose.headCenter.dx, _standbyY),
        crossbarY: _standbyY,
      );
      return _interpolatePose(lastFramePose, target, frame.easedProgress);
    }
    final centered = const _PrintheadPose(
      headCenter: ui.Offset(_standbyHeadCenterX, _standbyY),
      crossbarY: _standbyY,
    );
    final lifted = _PrintheadPose(
      headCenter: ui.Offset(lastFramePose.headCenter.dx, _standbyY),
      crossbarY: _standbyY,
    );
    return _interpolatePose(lifted, centered, frame.easedProgress);
  }

  _PrintheadPose _artworkSweepPose(
    PrinterFreeSmallSlotGeometry geometry,
    int pass,
    PrintSweepDirection direction,
    double progress,
  ) {
    final safePass = pass.clamp(0, 4);
    final y = geometry.scanRect.top +
        (safePass + 0.5) / 5 * geometry.scanRect.height;
    final left = geometry.projectPoint(ui.Offset(geometry.scanRect.left, y));
    final right = geometry.projectPoint(ui.Offset(geometry.scanRect.right, y));
    final projectedWidth = (right.dx - left.dx).abs();
    final insetFraction = (PrinterStageGeometry.printHeadRect.width / 2 /
            projectedWidth)
        .clamp(0.0, 0.45)
        .toDouble();
    final startFraction = direction == PrintSweepDirection.leftToRight
        ? insetFraction
        : 1 - insetFraction;
    final endFraction = direction == PrintSweepDirection.leftToRight
        ? 1 - insetFraction
        : insetFraction;
    final fraction = _lerp(
      startFraction,
      endFraction,
      progress.clamp(0.0, 1.0).toDouble(),
    );
    final sourceX = _lerp(
      geometry.scanRect.left,
      geometry.scanRect.right,
      fraction,
    );
    final point = geometry.projectPoint(ui.Offset(sourceX, y));
    return _PrintheadPose(headCenter: point, crossbarY: point.dy);
  }

  _PrintheadPose _nameSweepPose(
    PrinterFreeSmallSlotGeometry geometry,
    double progress,
  ) {
    final amount = _stutteredNameProgress(progress);
    final point = geometry.projectPoint(
      ui.Offset(
        _lerp(geometry.nameRect.left, geometry.nameRect.right, amount),
        geometry.nameRect.center.dy,
      ),
    );
    return _PrintheadPose(headCenter: point, crossbarY: point.dy);
  }

  _PrintheadPose _frameTracePose(
    PrinterFreeSmallSlotGeometry geometry,
    double progress,
  ) {
    final point = _pointOnPerimeter(geometry.frameRect, progress);
    final stagePoint = geometry.projectPoint(point);
    return _PrintheadPose(headCenter: stagePoint, crossbarY: stagePoint.dy);
  }

  _PrintheadPose _artworkStartPose(
    PrinterFreeSmallSlotGeometry geometry,
    int pass,
  ) {
    final direction = Task1FreeSmallMotionProfile
        .artworkDirections[pass.clamp(0, 4).toInt()];
    final y = geometry.scanRect.top +
        (pass + 0.5) / 5 * geometry.scanRect.height;
    final left = geometry.projectPoint(ui.Offset(geometry.scanRect.left, y));
    final right = geometry.projectPoint(ui.Offset(geometry.scanRect.right, y));
    final insetFraction = (PrinterStageGeometry.printHeadRect.width / 2 /
            (right.dx - left.dx).abs())
        .clamp(0.0, 0.45)
        .toDouble();
    final sourceFraction = direction == PrintSweepDirection.leftToRight
        ? insetFraction
        : 1 - insetFraction;
    final point = geometry.projectPoint(
      ui.Offset(
        _lerp(geometry.scanRect.left, geometry.scanRect.right, sourceFraction),
        y,
      ),
    );
    return _PrintheadPose(headCenter: point, crossbarY: point.dy);
  }

  _PrintheadPose _artworkEndPose(
    PrinterFreeSmallSlotGeometry geometry,
    int pass,
  ) {
    final direction = Task1FreeSmallMotionProfile
        .artworkDirections[pass.clamp(0, 4).toInt()];
    final y = geometry.scanRect.top +
        (pass + 0.5) / 5 * geometry.scanRect.height;
    final left = geometry.projectPoint(ui.Offset(geometry.scanRect.left, y));
    final right = geometry.projectPoint(ui.Offset(geometry.scanRect.right, y));
    final insetFraction = (PrinterStageGeometry.printHeadRect.width / 2 /
            (right.dx - left.dx).abs())
        .clamp(0.0, 0.45)
        .toDouble();
    final sourceFraction = direction == PrintSweepDirection.leftToRight
        ? 1 - insetFraction
        : insetFraction;
    final point = geometry.projectPoint(
      ui.Offset(
        _lerp(geometry.scanRect.left, geometry.scanRect.right, sourceFraction),
        y,
      ),
    );
    return _PrintheadPose(headCenter: point, crossbarY: point.dy);
  }

  _PrintheadPose _nameStartPose(PrinterFreeSmallSlotGeometry geometry) {
    final point = geometry.projectPoint(
      ui.Offset(geometry.nameRect.left, geometry.nameRect.center.dy),
    );
    return _PrintheadPose(headCenter: point, crossbarY: point.dy);
  }

  _PrintheadPose _nameEndPose(PrinterFreeSmallSlotGeometry geometry) {
    final point = geometry.projectPoint(
      ui.Offset(geometry.nameRect.right, geometry.nameRect.center.dy),
    );
    return _PrintheadPose(headCenter: point, crossbarY: point.dy);
  }

  _PrintheadPose _frameStartPose(PrinterFreeSmallSlotGeometry geometry) {
    final point = geometry.projectPoint(geometry.frameRect.topLeft);
    return _PrintheadPose(headCenter: point, crossbarY: point.dy);
  }

  _PrintheadPose _interpolatePose(
    _PrintheadPose from,
    _PrintheadPose to,
    double progress,
  ) {
    final amount = progress.clamp(0.0, 1.0).toDouble();
    return _PrintheadPose(
      headCenter: ui.Offset(
        _lerp(from.headCenter.dx, to.headCenter.dx, amount),
        _lerp(from.headCenter.dy, to.headCenter.dy, amount),
      ),
      crossbarY: _lerp(from.crossbarY, to.crossbarY, amount),
    );
  }

  _MechanismRects _mechanismRects(_PrintheadPose pose) {
    final y = pose.crossbarY.clamp(_standbyY, 980.0).toDouble();
    final verticalTravel = y - _standbyY;
    final leftSliderCenterX =
        _leftSliderCenterStandbyX + _leftRailDxPerDy * verticalTravel;
    final rightSliderCenterX =
        _rightSliderCenterStandbyX + _rightRailDxPerDy * verticalTravel;

    final leftSliderRect = ui.Rect.fromLTWH(
      leftSliderCenterX - PrinterStageGeometry.leftSliderRect.width / 2,
      y - PrinterStageGeometry.leftSliderRect.height / 2,
      PrinterStageGeometry.leftSliderRect.width,
      PrinterStageGeometry.leftSliderRect.height,
    );
    final rightSliderRect = ui.Rect.fromLTWH(
      rightSliderCenterX - PrinterStageGeometry.rightSliderRect.width / 2,
      y - PrinterStageGeometry.rightSliderRect.height / 2,
      PrinterStageGeometry.rightSliderRect.width,
      PrinterStageGeometry.rightSliderRect.height,
    );
    final leftBore = PrinterStageGeometry.mapAnchor(
      destination: leftSliderRect,
      sourceSize: PrinterStageGeometry.leftSliderSourceSize,
      sourceAnchor: PrinterStageGeometry.leftSliderBoreSource,
    );
    final rightBore = PrinterStageGeometry.mapAnchor(
      destination: rightSliderRect,
      sourceSize: PrinterStageGeometry.rightSliderSourceSize,
      sourceAnchor: PrinterStageGeometry.rightSliderBoreSource,
    );
    final crossbarRect = ui.Rect.fromLTRB(
      leftBore.dx,
      y - PrinterStageGeometry.crossbarRect.height / 2,
      math.max(leftBore.dx + 1, rightBore.dx).toDouble(),
      y + PrinterStageGeometry.crossbarRect.height / 2,
    );

    final halfHeadWidth = PrinterStageGeometry.printHeadRect.width / 2;
    final safeHeadCenterX = pose.headCenter.dx.clamp(
      leftBore.dx + halfHeadWidth,
      rightBore.dx - halfHeadWidth,
    ).toDouble();
    final printHeadRect = ui.Rect.fromLTWH(
      safeHeadCenterX - _headAnchorCenterX,
      y - _headAnchorY,
      PrinterStageGeometry.printHeadRect.width,
      PrinterStageGeometry.printHeadRect.height,
    );
    final lampGlowRect = ui.Rect.fromCenter(
      center: ui.Offset(safeHeadCenterX, printHeadRect.bottom + 18),
      width: printHeadRect.width * 1.42,
      height: printHeadRect.height * 0.82,
    );
    return _MechanismRects(
      crossbarRect: crossbarRect,
      leftSliderRect: leftSliderRect,
      rightSliderRect: rightSliderRect,
      printHeadRect: printHeadRect,
      lampGlowRect: lampGlowRect,
    );
  }

  ui.Path? _resolveRevealClip(PrintTimelineFrame frame) {
    final phase = frame.phase!;
    if (phase == PrinterMotionPhase.wholeSheetCurl) return null;

    final completedCount = phase == PrinterMotionPhase.returnToStandby
        ? slotOrder.length
        : (frame.cardIndex ?? 0).clamp(0, slotOrder.length);
    final path = ui.Path();
    for (var index = 0; index < completedCount; index++) {
      path.addPath(
        _slot(slotOrder[index]).projectedCardPath,
        ui.Offset.zero,
      );
    }

    if (phase == PrinterMotionPhase.awaitingNextCard ||
        phase == PrinterMotionPhase.cardTransfer ||
        phase == PrinterMotionPhase.returnToStandby) {
      return path;
    }

    final slotIndex = frame.slotIndex;
    if (slotIndex == null) return path;
    final geometry = _slot(slotIndex);

    if (phase == PrinterMotionPhase.verticalDescent) {
      switch (frame.targetRegion) {
        case MotionTargetRegion.artwork:
          _addCompletedArtworkBands(path, geometry, frame.passIndex ?? 0);
          break;
        case MotionTargetRegion.name:
          _addCompletedArtworkBands(path, geometry, 5);
          break;
        case MotionTargetRegion.frame:
          _addCompletedArtworkBands(path, geometry, 5);
          _addCompleteTextZones(path, geometry);
          break;
        case null:
          break;
      }
      return path;
    }

    if (phase == PrinterMotionPhase.artworkSweep) {
      final pass = (frame.passIndex ?? 0).clamp(0, 4).toInt();
      _addCompletedArtworkBands(path, geometry, pass);
      _addPartialArtworkBand(path, geometry, pass, frame.easedProgress);
      return path;
    }

    if (phase == PrinterMotionPhase.nameSweep) {
      _addCompletedArtworkBands(path, geometry, 5);
      final amount = _stutteredNameProgress(frame.progress);
      _addPartialTextZones(path, geometry, amount);
      return path;
    }

    if (phase == PrinterMotionPhase.frameTrace) {
      _addCompletedArtworkBands(path, geometry, 5);
      _addCompleteTextZones(path, geometry);
      _addFrameTraceClip(path, geometry, frame.easedProgress);
    }
    return path;
  }

  void _addCompleteTextZones(
    ui.Path path,
    PrinterFreeSmallSlotGeometry geometry,
  ) {
    path.addPath(geometry.projectRectPath(geometry.nameRect), ui.Offset.zero);
    final footer = geometry.footerRect;
    if (footer != null) {
      path.addPath(geometry.projectRectPath(footer), ui.Offset.zero);
    }
  }

  void _addPartialTextZones(
    ui.Path path,
    PrinterFreeSmallSlotGeometry geometry,
    double progress,
  ) {
    final amount = progress.clamp(0.0, 1.0).toDouble();
    if (amount <= 0) return;

    _addPartialTextZone(path, geometry, geometry.nameRect, amount);
    final footer = geometry.footerRect;
    if (footer != null) {
      _addPartialTextZone(path, geometry, footer, amount);
    }
  }

  void _addPartialTextZone(
    ui.Path path,
    PrinterFreeSmallSlotGeometry geometry,
    ui.Rect rect,
    double amount,
  ) {
    path.addPath(
      geometry.projectRectPath(
        ui.Rect.fromLTRB(
          rect.left,
          rect.top,
          _lerp(rect.left, rect.right, amount),
          rect.bottom,
        ),
      ),
      ui.Offset.zero,
    );
  }

  void _addCompletedArtworkBands(
    ui.Path path,
    PrinterFreeSmallSlotGeometry geometry,
    int completedCount,
  ) {
    final count = completedCount.clamp(0, 5);
    for (var pass = 0; pass < count; pass++) {
      path.addPath(
        geometry.projectRectPath(_artworkBandRect(geometry, pass)),
        ui.Offset.zero,
      );
    }
  }

  void _addPartialArtworkBand(
    ui.Path path,
    PrinterFreeSmallSlotGeometry geometry,
    int pass,
    double progress,
  ) {
    final amount = progress.clamp(0.0, 1.0).toDouble();
    if (amount <= 0) return;
    final band = _artworkBandRect(geometry, pass);
    final direction = Task1FreeSmallMotionProfile.artworkDirections[pass];
    final partial = direction == PrintSweepDirection.leftToRight
        ? ui.Rect.fromLTRB(
            band.left,
            band.top,
            _lerp(band.left, band.right, amount),
            band.bottom,
          )
        : ui.Rect.fromLTRB(
            _lerp(band.right, band.left, amount),
            band.top,
            band.right,
            band.bottom,
          );
    path.addPath(geometry.projectRectPath(partial), ui.Offset.zero);
  }

  ui.Rect _artworkBandRect(
    PrinterFreeSmallSlotGeometry geometry,
    int pass,
  ) {
    final bandHeight = geometry.scanRect.height / 5;
    final top = geometry.scanRect.top + pass * bandHeight;
    final bottom = pass == 4
        ? geometry.scanRect.bottom
        : geometry.scanRect.top + (pass + 1) * bandHeight;
    return ui.Rect.fromLTRB(
      geometry.scanRect.left,
      top,
      geometry.scanRect.right,
      bottom,
    );
  }

  void _addFrameTraceClip(
    ui.Path path,
    PrinterFreeSmallSlotGeometry geometry,
    double progress,
  ) {
    _addPerimeterStrips(
      path,
      geometry,
      geometry.frameRect,
      geometry.frameStrokeWidth,
      progress,
    );
    _addPerimeterStrips(
      path,
      geometry,
      geometry.frameRect.deflate(14),
      geometry.innerAccentWidth,
      progress,
    );
  }

  void _addPerimeterStrips(
    ui.Path output,
    PrinterFreeSmallSlotGeometry geometry,
    ui.Rect rect,
    double strokeWidth,
    double progress,
  ) {
    final half = strokeWidth / 2 + 1;
    var remaining =
        progress.clamp(0.0, 1.0) * 2 * (rect.width + rect.height);

    final topLength = math.min(remaining, rect.width).toDouble();
    if (topLength > 0) {
      output.addPath(
        geometry.projectRectPath(
          ui.Rect.fromLTRB(
            rect.left - half,
            rect.top - half,
            rect.left + topLength,
            rect.top + half,
          ),
        ),
        ui.Offset.zero,
      );
    }
    remaining = math.max(0.0, remaining - rect.width).toDouble();

    final rightLength = math.min(remaining, rect.height).toDouble();
    if (rightLength > 0) {
      output.addPath(
        geometry.projectRectPath(
          ui.Rect.fromLTRB(
            rect.right - half,
            rect.top - half,
            rect.right + half,
            rect.top + rightLength,
          ),
        ),
        ui.Offset.zero,
      );
    }
    remaining = math.max(0.0, remaining - rect.height).toDouble();

    final bottomLength = math.min(remaining, rect.width).toDouble();
    if (bottomLength > 0) {
      output.addPath(
        geometry.projectRectPath(
          ui.Rect.fromLTRB(
            rect.right - bottomLength,
            rect.bottom - half,
            rect.right + half,
            rect.bottom + half,
          ),
        ),
        ui.Offset.zero,
      );
    }
    remaining = math.max(0.0, remaining - rect.width).toDouble();

    final leftLength = math.min(remaining, rect.height).toDouble();
    if (leftLength > 0) {
      output.addPath(
        geometry.projectRectPath(
          ui.Rect.fromLTRB(
            rect.left - half,
            rect.bottom - leftLength,
            rect.left + half,
            rect.bottom + half,
          ),
        ),
        ui.Offset.zero,
      );
    }
  }

  ui.Offset _pointOnPerimeter(ui.Rect rect, double progress) {
    final perimeter = 2 * (rect.width + rect.height);
    var distance = (progress.clamp(0.0, 1.0) * perimeter).toDouble();
    if (distance <= rect.width) {
      return ui.Offset(rect.left + distance, rect.top);
    }
    distance -= rect.width;
    if (distance <= rect.height) {
      return ui.Offset(rect.right, rect.top + distance);
    }
    distance -= rect.height;
    if (distance <= rect.width) {
      return ui.Offset(rect.right - distance, rect.bottom);
    }
    distance -= rect.width;
    return ui.Offset(rect.left, rect.bottom - distance);
  }

  double _stutteredNameProgress(double progress) {
    final safe = progress.clamp(0.0, 1.0).toDouble();
    if (safe >= 1) return 1;
    const steps = 9;
    const pauseFraction = 0.055;
    final scaled = safe * steps;
    final step = scaled.floor();
    final local = scaled - step;
    if (local <= pauseFraction) return step / steps;
    final movement = ((local - pauseFraction) / (1 - pauseFraction))
        .clamp(0.0, 1.0)
        .toDouble();
    return (step + Curves.easeInOutCubic.transform(movement)) / steps;
  }

  PrinterFreeSmallSlotGeometry _slot(int index) {
    if (index < 0 || index >= sheet.slots.length) {
      throw RangeError.index(index, sheet.slots, 'slotIndex');
    }
    final geometry = sheet.slots[index];
    if (geometry.slotIndex != index) {
      throw StateError('Prepared geometry is not in physical slot order.');
    }
    return geometry;
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

class _PrintheadPose {
  const _PrintheadPose({
    required this.headCenter,
    required this.crossbarY,
  });

  final ui.Offset headCenter;
  final double crossbarY;
}

class _MechanismRects {
  const _MechanismRects({
    required this.crossbarRect,
    required this.leftSliderRect,
    required this.rightSliderRect,
    required this.printHeadRect,
    required this.lampGlowRect,
  });

  final ui.Rect crossbarRect;
  final ui.Rect leftSliderRect;
  final ui.Rect rightSliderRect;
  final ui.Rect printHeadRect;
  final ui.Rect lampGlowRect;
}
