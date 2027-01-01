import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'runtime_asset_archive.dart';

/// Geometry is fixed in the approved 1536 x 1536 standby artboard.
class PrinterStageGeometry {
  static const Size canvasSize = Size(1536, 1536);

  static const Rect crossbarRect = Rect.fromLTWH(206, 215, 1125, 41);
  static const Rect leftSliderRect = Rect.fromLTWH(107, 176, 113, 119);
  static const Rect rightSliderRect = Rect.fromLTWH(1318, 178, 110, 115);
  static const Rect printHeadRect = Rect.fromLTWH(670, 200, 195, 127);

  static const Size leftSliderSourceSize = Size(252, 265);
  static const Size rightSliderSourceSize = Size(253, 265);
  static const Size printHeadSourceSize = Size(476, 309);

  static const Offset leftSliderBoreSource = Offset(221.5, 132.5);
  static const Offset rightSliderBoreSource = Offset(31.5, 132.5);
  static const Offset printHeadLeftEarSource = Offset(37, 87);
  static const Offset printHeadRightEarSource = Offset(438, 87);
  static const Offset printHeadNozzleSource = Offset(239, 240);

  static const bool standbyLampEnabled = false;

  static Offset mapAnchor({
    required Rect destination,
    required Size sourceSize,
    required Offset sourceAnchor,
  }) => Offset(
    destination.left + sourceAnchor.dx * destination.width / sourceSize.width,
    destination.top + sourceAnchor.dy * destination.height / sourceSize.height,
  );

  static Offset get standbyLeftBore => mapAnchor(
    destination: leftSliderRect,
    sourceSize: leftSliderSourceSize,
    sourceAnchor: leftSliderBoreSource,
  );

  static Offset get standbyRightBore => mapAnchor(
    destination: rightSliderRect,
    sourceSize: rightSliderSourceSize,
    sourceAnchor: rightSliderBoreSource,
  );

  static Offset get standbyPrintHeadLeftEar => mapAnchor(
    destination: printHeadRect,
    sourceSize: printHeadSourceSize,
    sourceAnchor: printHeadLeftEarSource,
  );

  static Offset get standbyPrintHeadRightEar => mapAnchor(
    destination: printHeadRect,
    sourceSize: printHeadSourceSize,
    sourceAnchor: printHeadRightEarSource,
  );

  static Offset get standbyNozzle => mapAnchor(
    destination: printHeadRect,
    sourceSize: printHeadSourceSize,
    sourceAnchor: printHeadNozzleSource,
  );
}

/// Splits the approved composite background into a fixed environment and a
/// transparent paper layer. Their initial composite reproduces the source
/// image; the paper layer can then move without duplicating the printer body.
class PrinterPaperSurface {
  static const Rect artboard = Rect.fromLTWH(0, 0, 1536, 1536);

  static ui.Path get pagePath {
    // The top roller/body remains part of the fixed scene. Paper motion
    // begins at the approved printable-area boundary (Y=250).
    final path = ui.Path()
      ..moveTo(283, 250)
      ..lineTo(1253, 250)
      ..lineTo(1264, 300)
      ..lineTo(1286, 400)
      ..lineTo(1308, 500)
      ..lineTo(1331, 600)
      ..lineTo(1353, 700)
      ..lineTo(1376, 800)
      ..lineTo(1398, 900)
      ..lineTo(1421, 1000)
      ..lineTo(1444, 1100)
      ..lineTo(1456, 1150)
      ..lineTo(1467, 1200)
      ..lineTo(1472, 1220)
      ..lineTo(1476, 1240)
      ..lineTo(1480, 1260)
      ..lineTo(1483, 1280)
      ..lineTo(1484, 1300)
      ..cubicTo(1490, 1322, 1484, 1352, 1470, 1376)
      ..lineTo(1460, 1436)
      ..lineTo(74, 1436)
      ..lineTo(64, 1376)
      ..cubicTo(50, 1352, 45, 1322, 51, 1300)
      ..lineTo(53, 1280)
      ..lineTo(55, 1260)
      ..lineTo(59, 1240)
      ..lineTo(64, 1220)
      ..lineTo(68, 1200)
      ..lineTo(80, 1150)
      ..lineTo(91, 1100)
      ..lineTo(115, 1000)
      ..lineTo(137, 900)
      ..lineTo(160, 800)
      ..lineTo(183, 700)
      ..lineTo(205, 600)
      ..lineTo(227, 500)
      ..lineTo(250, 400)
      ..lineTo(272, 300)
      ..lineTo(283, 250)
      ..close();
    return path;
  }

  static Future<PrinterPaperLayers> split(ui.Image source) async {
    final page = pagePath;

    final environment = await _rasterize((canvas) {
      canvas.saveLayer(artboard, ui.Paint());
      canvas.drawImageRect(source, artboard, artboard, ui.Paint());
      canvas.save();
      canvas.clipPath(page);
      canvas.drawColor(const ui.Color(0x00000000), ui.BlendMode.clear);
      canvas.restore();
      canvas.restore();
    });

    final paper = await _rasterize((canvas) {
      canvas.save();
      canvas.clipPath(page);
      canvas.drawImageRect(source, artboard, artboard, ui.Paint());
      canvas.restore();
    });

    final curlLip = await _rasterize((canvas) {
      canvas.save();
      canvas.clipPath(page);
      canvas.clipRect(const ui.Rect.fromLTRB(0, 1410, 1536, 1436));
      canvas.drawImageRect(source, artboard, artboard, ui.Paint());
      canvas.restore();
    });

    return PrinterPaperLayers(
      environment: environment,
      blankPaper: paper,
      curlLip: curlLip,
    );
  }

  static Future<ui.Image> _rasterize(
    void Function(ui.Canvas canvas) draw,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    draw(canvas);
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(1536, 1536);
    } finally {
      picture.dispose();
    }
  }
}

class PrinterPaperLayers {
  const PrinterPaperLayers({
    required this.environment,
    required this.blankPaper,
    required this.curlLip,
  });

  final ui.Image environment;
  final ui.Image blankPaper;
  final ui.Image curlLip;
}

class PrinterStageImages {
  const PrinterStageImages({
    required this.background,
    required this.crossbar,
    required this.leftSlider,
    required this.rightSlider,
    required this.printHead,
    this.blankPaper,
    this.curlLip,
  });

  /// The approved scene with the paper region removed.
  final ui.Image background;

  /// The approved paper pixels, isolated with their original texture/shading.
  final ui.Image? blankPaper;

  /// Small foreground lip used to preserve the front curl occlusion.
  final ui.Image? curlLip;

  final ui.Image crossbar;
  final ui.Image leftSlider;
  final ui.Image rightSlider;
  final ui.Image printHead;

  static Future<PrinterStageImages> load(RuntimeAssetArchive archive) async {
    final original = await archive.decodeImage(
      'background/PFP_Printer_Static_Background_With_Paper.png',
    );
    final dynamicImages = await Future.wait<ui.Image>([
      archive.decodeImage('mechanism/01_crossbar.png'),
      archive.decodeImage('mechanism/02_slider_left.png'),
      archive.decodeImage('mechanism/03_slider_right.png'),
      archive.decodeImage('mechanism/04_print_head.png'),
    ]);

    try {
      final paperLayers = await PrinterPaperSurface.split(original);
      return PrinterStageImages(
        background: paperLayers.environment,
        blankPaper: paperLayers.blankPaper,
        curlLip: paperLayers.curlLip,
        crossbar: dynamicImages[0],
        leftSlider: dynamicImages[1],
        rightSlider: dynamicImages[2],
        printHead: dynamicImages[3],
      );
    } catch (_) {
      for (final image in dynamicImages) {
        image.dispose();
      }
      rethrow;
    } finally {
      original.dispose();
    }
  }

  void dispose() {
    background.dispose();
    blankPaper?.dispose();
    curlLip?.dispose();
    crossbar.dispose();
    leftSlider.dispose();
    rightSlider.dispose();
    printHead.dispose();
  }
}

/// One immutable set of inputs for the single Canvas painter.
/// All images and paths are prepared before the active timeline begins.
class PrinterStageFrame {
  PrinterStageFrame({
    required this.crossbarRect,
    required this.leftSliderRect,
    required this.rightSliderRect,
    required this.printHeadRect,
    this.preparedArtworkLayer,
    this.revealClip,
    this.photoRevealClip,
    this.nameRevealClip,
    this.frameRevealClip,
    this.lampGlow,
    this.lampGlowRect,
    this.lampEnabled = false,
    this.movingSheetLayer,
    this.paperFeedProgress = 0,
    this.paperFeedShift = 420,
  }) : assert(
         preparedArtworkLayer == null ||
             (preparedArtworkLayer.width == 1536 &&
                 preparedArtworkLayer.height == 1536),
       ),
       assert(
         movingSheetLayer == null ||
             (movingSheetLayer.width == 1536 &&
                 movingSheetLayer.height == 1536),
       ),
       assert(paperFeedProgress >= 0 && paperFeedProgress <= 1);

  const PrinterStageFrame.standby()
    : crossbarRect = PrinterStageGeometry.crossbarRect,
      leftSliderRect = PrinterStageGeometry.leftSliderRect,
      rightSliderRect = PrinterStageGeometry.rightSliderRect,
      printHeadRect = PrinterStageGeometry.printHeadRect,
      preparedArtworkLayer = null,
      revealClip = null,
      photoRevealClip = null,
      nameRevealClip = null,
      frameRevealClip = null,
      lampGlow = null,
      lampGlowRect = null,
      lampEnabled = PrinterStageGeometry.standbyLampEnabled,
      movingSheetLayer = null,
      paperFeedProgress = 0,
      paperFeedShift = 420;

  final Rect crossbarRect;
  final Rect leftSliderRect;
  final Rect rightSliderRect;
  final Rect printHeadRect;

  /// One prepared full-artboard artwork raster. Stage clips reveal it in order.
  final ui.Image? preparedArtworkLayer;

  /// Legacy single clip retained for the existing static preview harness.
  final ui.Path? revealClip;

  final ui.Path? photoRevealClip;
  final ui.Path? nameRevealClip;
  final ui.Path? frameRevealClip;

  /// Optional preprepared lamp glow retained for callers with a custom asset.
  final ui.Image? lampGlow;
  final Rect? lampGlowRect;
  final bool lampEnabled;

  /// Paper texture plus printed artwork, prepared once before the feed phase.
  final ui.Image? movingSheetLayer;

  /// Feed progress from the same print timeline; no second ticker is used.
  final double paperFeedProgress;

  /// Displacement of the sheet, derived from the active sheet geometry.
  final double paperFeedShift;
}

/// One Canvas renderer for standby, card printing, return and paper feed.
class PrinterStage extends StatelessWidget {
  const PrinterStage({
    super.key,
    required this.images,
    this.frame = const PrinterStageFrame.standby(),
  });

  final PrinterStageImages images;
  final PrinterStageFrame frame;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _PrinterStagePainter(images, frame),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _PrinterStagePainter extends CustomPainter {
  const _PrinterStagePainter(this.images, this.frame);

  final PrinterStageImages images;
  final PrinterStageFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    final fitted = applyBoxFit(
      BoxFit.contain,
      PrinterStageGeometry.canvasSize,
      size,
    );
    final target = Alignment.center.inscribe(
      fitted.destination,
      Offset.zero & size,
    );

    canvas.save();
    canvas.clipRect(target);
    canvas.translate(target.left, target.top);
    canvas.scale(
      target.width / PrinterStageGeometry.canvasSize.width,
      target.height / PrinterStageGeometry.canvasSize.height,
    );

    const artboardRect = Rect.fromLTWH(0, 0, 1536, 1536);
    _draw(canvas, images.background, artboardRect);

    final movingSheet = frame.movingSheetLayer;
    if (movingSheet != null) {
      _drawFedSheet(canvas, movingSheet);
      final curlLip = images.curlLip;
      if (curlLip != null && frame.paperFeedProgress > 0) {
        _draw(canvas, curlLip, artboardRect);
      }
    } else {
      final blankPaper = images.blankPaper;
      if (blankPaper != null) {
        _draw(canvas, blankPaper, artboardRect);
      }
      _drawArtwork(canvas);
    }

    // Dynamic mechanism remains above the paper/artwork layers.
    _draw(canvas, images.crossbar, frame.crossbarRect);
    _draw(canvas, images.leftSlider, frame.leftSliderRect);
    _draw(canvas, images.rightSlider, frame.rightSliderRect);

    _draw(canvas, images.printHead, frame.printHeadRect);

    final lampGlow = frame.lampGlow;
    final lampGlowRect = frame.lampGlowRect;
    if (lampGlow != null && lampGlowRect != null) {
      _draw(canvas, lampGlow, lampGlowRect);
    } else if (frame.lampEnabled) {
      _drawNozzleGlow(canvas);
    }
    canvas.restore();
  }

  void _drawArtwork(Canvas canvas) {
    final artwork = frame.preparedArtworkLayer;
    if (artwork == null) return;

    final photoClip = frame.photoRevealClip;
    final nameClip = frame.nameRevealClip;
    final frameClip = frame.frameRevealClip;

    if (photoClip != null || nameClip != null || frameClip != null) {
      _drawClippedArtwork(canvas, artwork, photoClip);
      _drawClippedArtwork(canvas, artwork, nameClip);
      _drawClippedArtwork(canvas, artwork, frameClip);
      return;
    }

    final revealClip = frame.revealClip;
    if (revealClip == null) {
      _draw(canvas, artwork, PrinterPaperSurface.artboard);
      return;
    }

    canvas.save();
    canvas.clipPath(revealClip);
    _draw(canvas, artwork, PrinterPaperSurface.artboard);
    canvas.restore();
  }

  void _drawClippedArtwork(Canvas canvas, ui.Image artwork, ui.Path? clip) {
    if (clip == null || clip.computeMetrics().isEmpty) return;
    canvas.save();
    canvas.clipPath(clip);
    _draw(canvas, artwork, PrinterPaperSurface.artboard);
    canvas.restore();
  }

  /// The outgoing sheet is mapped onto the same curved paper surface. A fresh
  /// blank segment is revealed behind it at the printer mouth; texture and all
  /// printed cards remain part of the same image mesh.
  void _drawFedSheet(Canvas canvas, ui.Image sheet) {
    final progress = frame.paperFeedProgress.clamp(0.0, 1.0).toDouble();
    final shift = frame.paperFeedShift * progress;

    final blankPaper = images.blankPaper;
    if (blankPaper != null && shift > 0) {
      canvas.save();
      canvas.clipPath(PrinterPaperSurface.pagePath);
      canvas.clipRect(Rect.fromLTRB(0, 250, 1536, 250 + shift));
      _draw(canvas, blankPaper, PrinterPaperSurface.artboard);
      canvas.restore();
    }

    canvas.save();
    canvas.clipPath(PrinterPaperSurface.pagePath);
    _drawPaperMesh(canvas, sheet, progress, shift);
    canvas.restore();
  }

  void _drawPaperMesh(
    Canvas canvas,
    ui.Image sheet,
    double progress,
    double shift,
  ) {
    const columns = 12;
    const rows = 18;
    final vertexCount = (columns + 1) * (rows + 1);
    final positions = Float32List(vertexCount * 2);
    final textureCoordinates = Float32List(vertexCount * 2);
    final indices = _paperMeshIndices;
    var vertex = 0;

    final visibleSourceBottom = (1436 - shift).clamp(250.0, 1436.0).toDouble();
    for (var row = 0; row <= rows; row++) {
      final y = 250 + (visibleSourceBottom - 250) * row / rows;
      final leftSource = _paperEdge(y, left: true);
      final rightSource = _paperEdge(y, left: false);
      for (var column = 0; column <= columns; column++) {
        final u = column / columns;
        final sourceX = leftSource + (rightSource - leftSource) * u;
        final shiftedY = y + shift;
        var targetY = shiftedY;
        if (shiftedY > 1300) {
          // Keep the 1220..1300 transition continuous. Only the front curl
          // compresses the departing sheet as the feed completes.
          final curlProgress = ((shiftedY - 1300) / 136)
              .clamp(0.0, 1.0)
              .toDouble();
          final curledY = 1300 + 136 * math.sin(curlProgress * math.pi / 2);
          targetY = shiftedY + (curledY - shiftedY) * progress;
        }
        targetY = targetY.clamp(250.0, 1436.0).toDouble();
        final leftTarget = _paperEdge(targetY, left: true);
        final rightTarget = _paperEdge(targetY, left: false);
        final targetX = leftTarget + (rightTarget - leftTarget) * u;

        positions[vertex * 2] = targetX;
        positions[vertex * 2 + 1] = targetY;
        textureCoordinates[vertex * 2] = sourceX;
        textureCoordinates[vertex * 2 + 1] = y;
        vertex++;
      }
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: textureCoordinates,
      indices: indices,
    );
    final shader = ui.ImageShader(
      sheet,
      ui.TileMode.clamp,
      ui.TileMode.clamp,
      Float64List.fromList(const [
        1,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        1,
      ]),
    );
    try {
      canvas.drawVertices(
        vertices,
        ui.BlendMode.srcOver,
        Paint()
          ..shader = shader
          ..filterQuality = FilterQuality.high
          ..isAntiAlias = true,
      );
    } finally {
      shader.dispose();
      vertices.dispose();
    }
  }

  double _paperEdge(double y, {required bool left}) {
    const samples = <({double y, double left, double right})>[
      (y: 250, left: 283, right: 1253),
      (y: 300, left: 272, right: 1264),
      (y: 500, left: 228, right: 1308),
      (y: 700, left: 183, right: 1353),
      (y: 900, left: 138, right: 1398),
      (y: 1100, left: 92, right: 1444),
      (y: 1220, left: 64, right: 1472),
      (y: 1260, left: 56, right: 1480),
      (y: 1300, left: 51, right: 1485),
      (y: 1340, left: 49, right: 1485),
      (y: 1380, left: 54, right: 1480),
      (y: 1436, left: 74, right: 1460),
    ];
    final bounded = y.clamp(samples.first.y, samples.last.y).toDouble();
    for (var index = 0; index < samples.length - 1; index++) {
      final a = samples[index];
      final b = samples[index + 1];
      if (bounded >= a.y && bounded <= b.y) {
        final t = (bounded - a.y) / (b.y - a.y);
        final aX = left ? a.left : a.right;
        final bX = left ? b.left : b.right;
        return aX + (bX - aX) * t;
      }
    }
    return left ? samples.last.left : samples.last.right;
  }

  static final Uint16List _paperMeshIndices = _buildPaperMeshIndices();

  static Uint16List _buildPaperMeshIndices() {
    const columns = 12;
    const rows = 18;
    final values = <int>[];
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final topLeft = row * (columns + 1) + column;
        final topRight = topLeft + 1;
        final bottomLeft = topLeft + columns + 1;
        final bottomRight = bottomLeft + 1;
        values
          ..add(topLeft)
          ..add(topRight)
          ..add(bottomLeft)
          ..add(topRight)
          ..add(bottomRight)
          ..add(bottomLeft);
      }
    }
    return Uint16List.fromList(values);
  }

  void _drawNozzleGlow(Canvas canvas) {
    final center = Offset(
      frame.printHeadRect.left +
          PrinterStageGeometry.printHeadNozzleSource.dx *
              frame.printHeadRect.width /
              PrinterStageGeometry.printHeadSourceSize.width,
      frame.printHeadRect.top +
          PrinterStageGeometry.printHeadNozzleSource.dy *
              frame.printHeadRect.height /
              PrinterStageGeometry.printHeadSourceSize.height,
    );
    final shader = ui.Gradient.radial(
      center,
      24,
      const [ui.Color(0xBFFFF2C9), ui.Color(0x66F6B95F), ui.Color(0x00F6B95F)],
      const [0, 0.48, 1],
    );
    try {
      canvas.drawCircle(
        center,
        24,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = shader,
      );
    } finally {
      shader.dispose();
    }
  }

  void _draw(Canvas canvas, ui.Image image, Rect destination) {
    final source = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    canvas.drawImageRect(
      image,
      source,
      destination,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(covariant _PrinterStagePainter oldDelegate) =>
      !identical(images, oldDelegate.images) ||
      !identical(frame, oldDelegate.frame);
}
