import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';

import 'print_timeline.dart';
import 'printer_artwork_composer.dart';
import 'printer_stage.dart';
import 'runtime_asset_archive.dart';
import 'synthetic_print_job.dart';

/// Exact geometry for one physical slot in an approved Free/Small sheet.
class PrinterTask1SlotGeometry {
  PrinterTask1SlotGeometry._({
    required this.slotNumber,
    required this.templateId,
    required this.transform,
    required this.frameRect,
    required this.photoBands,
    required this.nameRect,
    required this.nameBaseline,
    required this.frameCorners,
    required this.frameInnerRect,
    required this.frameStrokeWidth,
    required this.innerStrokeWidth,
    required this.avatarCenter,
    required this.avatarRadius,
  }) {
    final route = ui.Path()
      ..moveTo(frameCorners[0].dx, frameCorners[0].dy)
      ..lineTo(frameCorners[1].dx, frameCorners[1].dy)
      ..lineTo(frameCorners[2].dx, frameCorners[2].dy)
      ..lineTo(frameCorners[3].dx, frameCorners[3].dy)
      ..close();
    _frameMetric = route.computeMetrics().first;
    _framePerimeter = _frameMetric.length;
  }

  final int slotNumber;
  final String templateId;
  final PrinterProjectiveTransform transform;
  final ui.Rect frameRect;
  final List<ui.Rect> photoBands;
  final ui.Rect nameRect;
  final double nameBaseline;
  final List<ui.Offset> frameCorners;
  final ui.Rect frameInnerRect;
  final double frameStrokeWidth;
  final double innerStrokeWidth;
  final ui.Offset avatarCenter;
  final double avatarRadius;

  late final ui.PathMetric _frameMetric;
  late final double _framePerimeter;

  ui.Offset _map(ui.Offset point) => transform.transformPoint(point);

  ui.Offset get photoStart =>
      _map(ui.Offset(photoBands.first.left, photoBands.first.center.dy));

  ui.Offset get photoEnd =>
      _map(ui.Offset(photoBands.first.right, photoBands.first.center.dy));

  ui.Offset photoPoint(int passIndex, double progress) {
    final band = photoBands[passIndex];
    final reverse = passIndex.isOdd;
    final startX = reverse ? band.right : band.left;
    final endX = reverse ? band.left : band.right;
    return _map(ui.Offset(startX + (endX - startX) * progress, band.center.dy));
  }

  ui.Offset get nameStart => _map(ui.Offset(nameRect.left, nameBaseline - 8));

  ui.Offset get nameEnd => _map(ui.Offset(nameRect.right, nameBaseline - 8));

  ui.Offset namePoint(double progress) => _map(
    ui.Offset(nameRect.left + nameRect.width * progress, nameBaseline - 8),
  );

  ui.Offset get frameStart => frameCorners.first;

  double get frameTop =>
      frameCorners.map((point) => point.dy).reduce((a, b) => a < b ? a : b);

  double get framePathLength => _framePerimeter;

  ui.Offset framePoint(double progress) {
    final offset = _framePerimeter * progress.clamp(0.0, 1.0).toDouble();
    return _frameMetric
            .getTangentForOffset(
              offset.clamp(0.0, _frameMetric.length).toDouble(),
            )
            ?.position ??
        frameCorners.first;
  }

  ui.Offset get frameEnd => frameCorners.first;

  ui.Path fullPhotoMask() {
    final path = ui.Path();
    for (final band in photoBands) {
      path.addRect(band);
    }
    return _mapped(path);
  }

  ui.Path photoMaskThrough(
    int completedPasses, {
    int? activePass,
    double progress = 0,
  }) {
    final path = ui.Path();
    final count = completedPasses.clamp(0, photoBands.length);
    for (var index = 0; index < count; index++) {
      path.addRect(photoBands[index]);
    }
    if (activePass != null &&
        activePass >= count &&
        activePass < photoBands.length) {
      final band = photoBands[activePass];
      final reverse = activePass.isOdd;
      final startX = reverse ? band.right : band.left;
      final endX = reverse ? band.left : band.right;
      final currentX =
          startX + (endX - startX) * progress.clamp(0.0, 1.0).toDouble();
      final left = math.min(startX, currentX).toDouble();
      final right = math.max(startX, currentX).toDouble();
      if (right - left > 0.1) {
        path.addRect(ui.Rect.fromLTRB(left, band.top, right, band.bottom));
      }
    }
    return _mapped(path);
  }

  ui.Path fullNameMask() => _mapped(ui.Path()..addRect(nameRect));

  ui.Path nameMask(double progress) {
    final right =
        nameRect.left + nameRect.width * progress.clamp(0.0, 1.0).toDouble();
    if (right <= nameRect.left) return ui.Path();
    return _mapped(
      ui.Path()..addRect(
        ui.Rect.fromLTRB(nameRect.left, nameRect.top, right, nameRect.bottom),
      ),
    );
  }

  ui.Path fullFrameMask() => frameMask(1);

  ui.Path frameMask(double progress) {
    final path = ui.Path();
    final normalized = progress.clamp(0.0, 1.0).toDouble();
    _addPerimeterMask(path, frameRect, frameStrokeWidth, normalized);
    _addPerimeterMask(path, frameInnerRect, innerStrokeWidth, normalized);
    return _mapped(path);
  }

  void _addPerimeterMask(
    ui.Path output,
    ui.Rect rect,
    double strokeWidth,
    double progress,
  ) {
    if (strokeWidth <= 0 || progress <= 0) return;
    final points = <ui.Offset>[
      rect.topLeft,
      rect.topRight,
      rect.bottomRight,
      rect.bottomLeft,
      rect.topLeft,
    ];
    final scenePoints = points.map(_map).toList(growable: false);
    final lengths = <double>[];
    var total = 0.0;
    for (var i = 0; i < 4; i++) {
      final length = (scenePoints[i + 1] - scenePoints[i]).distance;
      lengths.add(length);
      total += length;
    }
    var distanceRemaining = total * progress;
    for (var i = 0; i < 4 && distanceRemaining > 0; i++) {
      final fraction = (distanceRemaining / lengths[i])
          .clamp(0.0, 1.0)
          .toDouble();
      final start = points[i];
      final end = start + (points[i + 1] - start) * fraction;
      _addStrokeSegment(output, start, end, strokeWidth);
      distanceRemaining -= lengths[i];
    }
  }

  static void _addStrokeSegment(
    ui.Path path,
    ui.Offset start,
    ui.Offset end,
    double width,
  ) {
    final delta = end - start;
    final length = delta.distance;
    if (length <= 0.001 || width <= 0) return;
    final normal =
        ui.Offset(-delta.dy / length, delta.dx / length) * (width / 2);
    path.addPolygon(<ui.Offset>[
      start + normal,
      end + normal,
      end - normal,
      start - normal,
    ], true);
  }

  ui.Path _mapped(ui.Path path) => path.transform(transform.matrix4);

  factory PrinterTask1SlotGeometry.fromAssets({
    required RuntimeAssetArchive archive,
    required String sheetTemplateId,
    required int slotNumber,
    required String cardTemplateId,
  }) {
    final mapping = archive.readJson(
      'layout/mapping/PFP_NewPaper_Layout_Mapping_Revision_v3.json',
    );
    final freeSmall = _mapOf(mapping['free_small_patterns']);
    final patterns = _mapOf(freeSmall['patterns']);
    final pattern = _mapOf(patterns[sheetTemplateId]);
    final slots = pattern['slots'] as List<dynamic>;
    final slot = slots
        .map(_mapOf)
        .firstWhere((item) => item['slot'] == slotNumber);
    final targetQuad = _quad(slot['target_frame_quad_new_background_px']);
    final sourceValues = (freeSmall['frame_source_rect_px'] as List<dynamic>)
        .map(_number)
        .toList(growable: false);
    final sourceFrame = ui.Rect.fromLTRB(
      sourceValues[0],
      sourceValues[1],
      sourceValues[2],
      sourceValues[3],
    );
    final transform = PrinterProjectiveTransform.fromRectToQuad(
      sourceFrame,
      targetQuad,
    );

    final layout = archive.readJson(
      'layout/master/$cardTemplateId.layout.json',
    );
    final frame = _mapOf(layout['frame']);
    final avatar = _mapOf(layout['avatar']);
    final displayName = _mapOf(layout['display_name']);

    final frameRect = ui.Rect.fromLTWH(
      _number(frame['x']),
      _number(frame['y']),
      _number(frame['width']),
      _number(frame['height']),
    );
    final photoTop = frameRect.top + 18;
    final photoBottom =
        _number(avatar['cy']) + _number(avatar['radius_px']) + 20;
    final photoHeight = (photoBottom - photoTop) / 5;
    final photoLeft = frameRect.left + 20;
    final photoRight = frameRect.right - 20;
    final photoBands = List<ui.Rect>.generate(
      5,
      (index) => ui.Rect.fromLTRB(
        photoLeft,
        photoTop + index * photoHeight,
        photoRight,
        photoTop + (index + 1) * photoHeight,
      ),
      growable: false,
    );

    final radius = _number(avatar['radius_px']);
    final avatarCenter = ui.Offset(
      _number(avatar['cx']),
      _number(avatar['cy']),
    );
    final ringBottom = _number(avatar['cy']) + radius + 10 + 9;
    final footer = _mapOf(layout['footer']);
    final footerTop = footer['enabled'] == true
        ? _number(footer['y'])
        : frameRect.bottom;
    final nameZoneTop = ringBottom + 18;
    final nameZoneBottom =
        math.min(frameRect.bottom, footerTop).toDouble() - 18;
    final nameCenter = _number(displayName['center_x']);
    final nameWidth = _number(displayName['max_width']);
    final nameRect = ui.Rect.fromLTRB(
      nameCenter - nameWidth / 2,
      nameZoneTop,
      nameCenter + nameWidth / 2,
      nameZoneBottom,
    );
    final frameInnerRect = ui.Rect.fromLTRB(
      frameRect.left + 14,
      frameRect.top + 14,
      frameRect.right - 14,
      frameRect.bottom - 14,
    );

    return PrinterTask1SlotGeometry._(
      slotNumber: slotNumber,
      templateId: cardTemplateId,
      transform: transform,
      frameRect: frameRect,
      photoBands: photoBands,
      nameRect: nameRect,
      nameBaseline: _number(displayName['baseline_y']),
      frameCorners: <ui.Offset>[
        transform.transformPoint(frameRect.topLeft),
        transform.transformPoint(frameRect.topRight),
        transform.transformPoint(frameRect.bottomRight),
        transform.transformPoint(frameRect.bottomLeft),
      ],
      frameInnerRect: frameInnerRect,
      frameStrokeWidth: _number(frame['stroke_width_px']),
      innerStrokeWidth: _number(frame['inner_accent_width_px']),
      avatarCenter: avatarCenter,
      avatarRadius: radius,
    );
  }
}

/// Holds the slot geometries and creates one continuous print profile per
/// incoming event. Each profile reuses the engine's existing single Ticker.
class PrinterTask1MotionPlan {
  PrinterTask1MotionPlan({
    required this.sheetTemplateId,
    required this.orderedSlots,
    required this.cardsBySlot,
  });

  final String sheetTemplateId;
  final List<int> orderedSlots;
  final Map<int, PrinterTask1SlotGeometry> cardsBySlot;

  PrintMotionProfile profileFor({
    required int orderIndex,
    required bool isFinalCard,
  }) {
    if (orderIndex < 0 || orderIndex >= orderedSlots.length) {
      throw RangeError.index(orderIndex, orderedSlots);
    }
    final slotNumber = orderedSlots[orderIndex];
    final active = cardsBySlot[slotNumber]!;
    final previousSlot = orderIndex == 0 ? null : orderedSlots[orderIndex - 1];
    final previous = previousSlot == null ? null : cardsBySlot[previousSlot]!;

    final segments = <MotionSegment>[];
    var cursor = Duration.zero;

    void add(
      PrinterMotionPhase phase,
      Duration duration, {
      int? passIndex,
      Curve curve = Curves.easeInOutCubic,
    }) {
      segments.add(
        MotionSegment(
          phase: phase,
          start: cursor,
          duration: duration,
          passIndex: passIndex,
          slotNumber: slotNumber,
          curve: curve,
        ),
      );
      cursor += duration;
    }

    final firstPhoto = active.photoStart;
    final moveStart = previous?.frameEnd ?? PrinterStageGeometry.standbyNozzle;
    add(
      PrinterMotionPhase.moveToPhotoStart,
      _travelDuration(moveStart, firstPhoto, 620),
    );

    for (var pass = 0; pass < 5; pass++) {
      final start = active.photoPoint(pass, 0);
      final end = active.photoPoint(pass, 1);
      add(
        PrinterMotionPhase.photoSweep,
        _travelDuration(start, end, 680),
        passIndex: pass,
        curve: Curves.linear,
      );
      if (pass < 4) {
        final nextStart = active.photoPoint(pass + 1, 0);
        add(
          PrinterMotionPhase.photoTurnaround,
          _travelDuration(end, nextStart, 760, minimumMs: 95, maximumMs: 240),
          passIndex: pass,
          curve: Curves.easeInOutSine,
        );
      }
    }

    final photoEnd = active.photoPoint(4, 1);
    add(
      PrinterMotionPhase.moveToNameStart,
      _travelDuration(photoEnd, active.nameStart, 650),
    );
    add(
      PrinterMotionPhase.nameWrite,
      _travelDuration(active.nameStart, active.nameEnd, 520),
      curve: Curves.linear,
    );
    add(
      PrinterMotionPhase.moveToFrameStart,
      _travelDuration(active.nameEnd, active.frameStart, 650),
    );
    final frameLength = active.framePathLength;
    add(
      PrinterMotionPhase.frameWrite,
      Duration(
        milliseconds: (frameLength / 1050 * 1000)
            .round()
            .clamp(450, 1600)
            .toInt(),
      ),
      curve: Curves.linear,
    );

    if (isFinalCard) {
      final finalFramePoint = active.frameEnd;
      final standbyNozzle = PrinterStageGeometry.standbyNozzle;
      add(
        PrinterMotionPhase.returnToStandby,
        _travelDuration(
          finalFramePoint,
          standbyNozzle,
          620,
          minimumMs: 560,
          maximumMs: 1300,
        ),
      );
      final feedDistance = feedDistanceForLastCard;
      add(
        PrinterMotionPhase.paperFeed,
        Duration(
          milliseconds: (feedDistance / 480 * 1000)
              .round()
              .clamp(900, 2200)
              .toInt(),
        ),
        curve: Curves.easeInOutCubic,
      );
    }

    return PrintMotionProfile(segments);
  }

  /// One feed distance for the physical sheet, independent of random print
  /// order. The lowest physical card reaches the top of the curl face (Y=1300).
  double get feedDistanceForLastCard {
    final lowestCardTop = cardsBySlot.values
        .map((card) => card.frameTop)
        .reduce((a, b) => math.max(a, b).toDouble());
    return PrinterPaperSurface.surfaceDistanceBetween(
      lowestCardTop,
      1300,
    );
  }

  static Duration _travelDuration(
    ui.Offset start,
    ui.Offset end,
    double speed, {
    int minimumMs = 180,
    int maximumMs = 1100,
  }) {
    final milliseconds = ((end - start).distance / speed * 1000).round();
    return Duration(
      milliseconds: milliseconds.clamp(minimumMs, maximumMs).toInt(),
    );
  }

  factory PrinterTask1MotionPlan.fromAssets({
    required RuntimeAssetArchive archive,
    required String sheetTemplateId,
    required List<String> cardTemplatesByPhysicalSlot,
    required List<int> orderedSlots,
  }) {
    if (cardTemplatesByPhysicalSlot.length != orderedSlots.length) {
      throw ArgumentError('Every physical slot must have one card template.');
    }
    final requiredSlots = List<int>.generate(
      orderedSlots.length,
      (index) => index + 1,
    );
    final sortedOrder = List<int>.of(orderedSlots)..sort();
    if (sortedOrder.length != requiredSlots.length) {
      throw ArgumentError(
        'Print order must contain each active physical slot once.',
      );
    }
    for (var index = 0; index < sortedOrder.length; index++) {
      if (sortedOrder[index] != index + 1) {
        throw ArgumentError(
          'Print order must contain each active physical slot once.',
        );
      }
    }
    final cards = <int, PrinterTask1SlotGeometry>{};
    for (var index = 0; index < cardTemplatesByPhysicalSlot.length; index++) {
      final slotNumber = index + 1;
      cards[slotNumber] = PrinterTask1SlotGeometry.fromAssets(
        archive: archive,
        sheetTemplateId: sheetTemplateId,
        slotNumber: slotNumber,
        cardTemplateId: cardTemplatesByPhysicalSlot[index],
      );
    }
    return PrinterTask1MotionPlan(
      sheetTemplateId: sheetTemplateId,
      orderedSlots: List<int>.unmodifiable(orderedSlots),
      cardsBySlot: Map<int, PrinterTask1SlotGeometry>.unmodifiable(cards),
    );
  }
}

/// Resolves timeline frames into geometry, reveal masks, lamp state and feed.
/// The card rasters are prepared once and reused throughout the animation.
class PrinterTask1FrameResolver {
  PrinterTask1FrameResolver({
    required this.plan,
    required this.artwork,
    required this.completedSlots,
    this.movingSheetLayer,
  });

  final PrinterTask1MotionPlan plan;
  final ui.Image artwork;
  final Set<int> completedSlots;
  final ui.Image? movingSheetLayer;

  PrinterStageFrame call(
    SyntheticPrintJob job,
    PrintTimelineFrame timelineFrame,
  ) {
    final slot = job.slotNumber;
    if (slot == null || !plan.cardsBySlot.containsKey(slot)) {
      return const PrinterStageFrame.standby();
    }
    final geometry = plan.cardsBySlot[slot]!;
    final phase = timelineFrame.phase;
    final progress = timelineFrame.easedProgress;

    final photoMask = ui.Path();
    final nameMask = ui.Path();
    final frameMask = ui.Path();

    for (final completedSlot in completedSlots) {
      final completed = plan.cardsBySlot[completedSlot];
      if (completed == null) continue;
      photoMask.addPath(completed.fullPhotoMask(), ui.Offset.zero);
      nameMask.addPath(completed.fullNameMask(), ui.Offset.zero);
      frameMask.addPath(completed.fullFrameMask(), ui.Offset.zero);
    }

    final isCurrentComplete = completedSlots.contains(slot);
    if (!isCurrentComplete) {
      if (phase == PrinterMotionPhase.photoSweep) {
        final pass = timelineFrame.passIndex ?? 0;
        photoMask.addPath(
          geometry.photoMaskThrough(pass, activePass: pass, progress: progress),
          ui.Offset.zero,
        );
      } else if (phase == PrinterMotionPhase.photoTurnaround) {
        final pass = timelineFrame.passIndex ?? 0;
        photoMask.addPath(geometry.photoMaskThrough(pass + 1), ui.Offset.zero);
      } else if (phase == PrinterMotionPhase.moveToNameStart) {
        photoMask.addPath(geometry.fullPhotoMask(), ui.Offset.zero);
      } else if (phase == PrinterMotionPhase.nameWrite) {
        photoMask.addPath(geometry.fullPhotoMask(), ui.Offset.zero);
        nameMask.addPath(
          geometry.nameMask(_stutteredProgress(progress)),
          ui.Offset.zero,
        );
      } else if (phase == PrinterMotionPhase.moveToFrameStart) {
        photoMask.addPath(geometry.fullPhotoMask(), ui.Offset.zero);
        nameMask.addPath(geometry.fullNameMask(), ui.Offset.zero);
      } else if (phase == PrinterMotionPhase.frameWrite) {
        photoMask.addPath(geometry.fullPhotoMask(), ui.Offset.zero);
        nameMask.addPath(geometry.fullNameMask(), ui.Offset.zero);
        frameMask.addPath(geometry.frameMask(progress), ui.Offset.zero);
      } else if (phase == PrinterMotionPhase.returnToStandby ||
          phase == PrinterMotionPhase.paperFeed) {
        photoMask.addPath(geometry.fullPhotoMask(), ui.Offset.zero);
        nameMask.addPath(geometry.fullNameMask(), ui.Offset.zero);
        frameMask.addPath(geometry.fullFrameMask(), ui.Offset.zero);
      }
    }

    var nozzlePoint = PrinterStageGeometry.standbyNozzle;
    final previousSlot = job.previousSlotNumber;
    final previous = previousSlot == null
        ? null
        : plan.cardsBySlot[previousSlot];

    switch (phase) {
      case PrinterMotionPhase.moveToPhotoStart:
        nozzlePoint = ui.Offset.lerp(
          previous?.frameEnd ?? PrinterStageGeometry.standbyNozzle,
          geometry.photoStart,
          progress,
        )!;
        break;
      case PrinterMotionPhase.photoSweep:
        nozzlePoint = geometry.photoPoint(
          timelineFrame.passIndex ?? 0,
          progress,
        );
        break;
      case PrinterMotionPhase.photoTurnaround:
        final pass = timelineFrame.passIndex ?? 0;
        nozzlePoint = ui.Offset.lerp(
          geometry.photoPoint(pass, 1),
          geometry.photoPoint(pass + 1, 0),
          progress,
        )!;
        break;
      case PrinterMotionPhase.moveToNameStart:
        nozzlePoint = ui.Offset.lerp(
          geometry.photoPoint(4, 1),
          geometry.nameStart,
          progress,
        )!;
        break;
      case PrinterMotionPhase.nameWrite:
        nozzlePoint = geometry.namePoint(_stutteredProgress(progress));
        break;
      case PrinterMotionPhase.moveToFrameStart:
        nozzlePoint = ui.Offset.lerp(
          geometry.nameEnd,
          geometry.frameStart,
          progress,
        )!;
        break;
      case PrinterMotionPhase.frameWrite:
        nozzlePoint = geometry.framePoint(progress);
        break;
      case PrinterMotionPhase.returnToStandby:
        nozzlePoint = ui.Offset.lerp(
          geometry.frameEnd,
          PrinterStageGeometry.standbyNozzle,
          Curves.easeInOutCubic.transform(timelineFrame.progress),
        )!;
        break;
      case PrinterMotionPhase.paperFeed:
        nozzlePoint = PrinterStageGeometry.standbyNozzle;
        break;
      default:
        nozzlePoint = PrinterStageGeometry.standbyNozzle;
        break;
    }

    final mechanism = PrinterTask1MechanismGeometry.forNozzle(nozzlePoint);
    final printing =
        phase == PrinterMotionPhase.photoSweep ||
        phase == PrinterMotionPhase.nameWrite ||
        phase == PrinterMotionPhase.frameWrite;
    final feeding = phase == PrinterMotionPhase.paperFeed;

    return PrinterStageFrame(
      crossbarRect: mechanism.crossbarRect,
      leftSliderRect: mechanism.leftSliderRect,
      rightSliderRect: mechanism.rightSliderRect,
      printHeadRect: mechanism.printHeadRect,
      preparedArtworkLayer: artwork,
      photoRevealClip: photoMask,
      nameRevealClip: nameMask,
      frameRevealClip: frameMask,
      lampEnabled: printing,
      movingSheetLayer: feeding ? movingSheetLayer : null,
      paperFeedProgress: feeding ? progress : 0,
      paperFeedDistance: plan.feedDistanceForLastCard,
    );
  }

  static double _stutteredProgress(double value) {
    final p = value.clamp(0.0, 1.0).toDouble();
    const steps = 14.0;
    final scaled = p * steps;
    final completed = scaled.floorToDouble();
    final withinStep = scaled - completed;
    final easedWithinStep = Curves.easeOut.transform(withinStep);
    // Most progress happens in short character-like bursts, followed by a
    // smaller continuous movement. The value never travels backwards.
    return ((completed + easedWithinStep * 0.78) / steps)
        .clamp(0.0, 1.0)
        .toDouble();
  }
}

class PrinterTask1MechanismGeometry {
  const PrinterTask1MechanismGeometry({
    required this.crossbarRect,
    required this.leftSliderRect,
    required this.rightSliderRect,
    required this.printHeadRect,
    required this.leftPrintHeadEar,
    required this.rightPrintHeadEar,
    required this.leftSliderBoreCenter,
    required this.rightSliderBoreCenter,
  });

  final ui.Rect crossbarRect;
  final ui.Rect leftSliderRect;
  final ui.Rect rightSliderRect;
  final ui.Rect printHeadRect;
  final ui.Offset leftPrintHeadEar;
  final ui.Offset rightPrintHeadEar;
  final ui.Offset leftSliderBoreCenter;
  final ui.Offset rightSliderBoreCenter;

  factory PrinterTask1MechanismGeometry.forNozzle(ui.Offset nozzle) {
    const samples = <({double y, double leftBore, double rightBore})>[
      (y: 200, leftBore: 223.5, rightBore: 1315.8),
      (y: 235.5, leftBore: 206.3, rightBore: 1331.7),
      (y: 300, leftBore: 175.0, rightBore: 1361.0),
      (y: 400, leftBore: 154.0, rightBore: 1382.0),
      (y: 500, leftBore: 134.0, rightBore: 1402.0),
      (y: 600, leftBore: 114.0, rightBore: 1422.0),
      (y: 700, leftBore: 93.0, rightBore: 1443.0),
      (y: 800, leftBore: 73.0, rightBore: 1463.0),
      (y: 900, leftBore: 55.0, rightBore: 1481.0),
      (y: 1000, leftBore: 36.0, rightBore: 1500.0),
    ];

    final printHeadRect = ui.Rect.fromLTWH(
      nozzle.dx -
          PrinterStageGeometry.printHeadNozzleSource.dx /
              PrinterStageGeometry.printHeadSourceSize.width *
              PrinterStageGeometry.printHeadRect.width,
      nozzle.dy -
          PrinterStageGeometry.printHeadNozzleSource.dy /
              PrinterStageGeometry.printHeadSourceSize.height *
              PrinterStageGeometry.printHeadRect.height,
      PrinterStageGeometry.printHeadRect.width,
      PrinterStageGeometry.printHeadRect.height,
    );

    // Use the actual black mounting-ear anchors as the crossbar reference.
    // The bar centreline must pass through both ear centres, not a guessed
    // nozzle-to-rail offset.
    final leftEar = PrinterStageGeometry.mapAnchor(
      destination: printHeadRect,
      sourceSize: PrinterStageGeometry.printHeadSourceSize,
      sourceAnchor: PrinterStageGeometry.printHeadLeftEarSource,
    );
    final rightEar = PrinterStageGeometry.mapAnchor(
      destination: printHeadRect,
      sourceSize: PrinterStageGeometry.printHeadSourceSize,
      sourceAnchor: PrinterStageGeometry.printHeadRightEarSource,
    );
    final barY = (leftEar.dy + rightEar.dy) / 2;

    var segmentIndex = 0;
    if (barY >= samples.last.y) {
      segmentIndex = samples.length - 2;
    } else {
      for (var index = 0; index < samples.length - 1; index++) {
        if (barY >= samples[index].y && barY <= samples[index + 1].y) {
          segmentIndex = index;
          break;
        }
      }
    }
    final a = samples[segmentIndex];
    final b = samples[segmentIndex + 1];
    final t = (barY - a.y) / (b.y - a.y);
    final leftBore = a.leftBore + (b.leftBore - a.leftBore) * t;
    final rightBore = a.rightBore + (b.rightBore - a.rightBore) * t;

    const leftWidth = 113.0;
    const leftHeight = 119.0;
    const rightWidth = 110.0;
    const rightHeight = 115.0;
    const crossbarHeight = 41.0;
    final leftSlider = ui.Rect.fromLTWH(
      leftBore - 221.5 / 252 * leftWidth,
      barY - 132.5 / 265 * leftHeight,
      leftWidth,
      leftHeight,
    );
    final rightSlider = ui.Rect.fromLTWH(
      rightBore - 31.5 / 253 * rightWidth,
      barY - 132.5 / 265 * rightHeight,
      rightWidth,
      rightHeight,
    );

    return PrinterTask1MechanismGeometry(
      crossbarRect: ui.Rect.fromLTRB(
        leftBore,
        barY - crossbarHeight / 2,
        rightBore,
        barY + crossbarHeight / 2,
      ),
      leftSliderRect: leftSlider,
      rightSliderRect: rightSlider,
      printHeadRect: printHeadRect,
      leftPrintHeadEar: leftEar,
      rightPrintHeadEar: rightEar,
      leftSliderBoreCenter: ui.Offset(leftBore, barY),
      rightSliderBoreCenter: ui.Offset(rightBore, barY),
    );
  }
}

Map<String, dynamic> _mapOf(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  throw FormatException('Expected JSON object.');
}

List<ui.Offset> _quad(Object? value) {
  if (value is! List || value.length != 4) {
    throw FormatException('Expected four mapping corners.');
  }
  return value
      .map((point) {
        if (point is! List || point.length != 2) {
          throw FormatException('Invalid mapping corner.');
        }
        return ui.Offset(_number(point[0]), _number(point[1]));
      })
      .toList(growable: false);
}

double _number(Object? value) {
  if (value is num && value.isFinite) return value.toDouble();
  throw FormatException('Expected finite number.');
}
