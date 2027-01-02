import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'printer_paper_surface_grid.dart';
import 'runtime_asset_archive.dart';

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
}

class PrinterStageImages {
  const PrinterStageImages({
    required this.environmentWithoutPaper,
    required this.paperTexture,
    required this.crossbar,
    required this.leftSlider,
    required this.rightSlider,
    required this.printHead,
  });

  final ui.Image environmentWithoutPaper;
  final ui.Image paperTexture;
  final ui.Image crossbar;
  final ui.Image leftSlider;
  final ui.Image rightSlider;
  final ui.Image printHead;

  static Future<PrinterStageImages> load(RuntimeAssetArchive archive) async {
    final images = await Future.wait<ui.Image>([
      archive.decodeImage('background/PFP_Printer_Environment_No_Paper.png'),
      archive.decodeImage('background/PFP_Printer_Paper_Texture.png'),
      archive.decodeImage('mechanism/01_crossbar.png'),
      archive.decodeImage('mechanism/02_slider_left.png'),
      archive.decodeImage('mechanism/03_slider_right.png'),
      archive.decodeImage('mechanism/04_print_head.png'),
    ]);
    return PrinterStageImages(
      environmentWithoutPaper: images[0],
      paperTexture: images[1],
      crossbar: images[2],
      leftSlider: images[3],
      rightSlider: images[4],
      printHead: images[5],
    );
  }

  void dispose() {
    environmentWithoutPaper.dispose();
    paperTexture.dispose();
    crossbar.dispose();
    leftSlider.dispose();
    rightSlider.dispose();
    printHead.dispose();
  }
}

/// One immutable set of inputs for the single Canvas painter.
///
/// [preparedArtworkLayer], when present, is a fully composed and projected
/// transparent 1536 x 1536 scene raster. It is prepared before animation and
/// reused during frames. [revealClip] is expressed in the same artboard
/// coordinates. The caller owns the lifetime of all supplied images and paths.
class PrinterStageFrame {
  PrinterStageFrame({
    required this.crossbarRect,
    required this.leftSliderRect,
    required this.rightSliderRect,
    required this.printHeadRect,
    this.paperFeedOffsetY = 0,
    this.showPaperGrid = false,
    this.preparedArtworkLayer,
    this.revealClip,
    this.lampGlow,
    this.lampGlowRect,
  }) : assert(
         paperFeedOffsetY.isFinite && paperFeedOffsetY >= 0,
         'Paper feed must continue through the lower hidden underside (positive Y).',
       ),
       assert(
         preparedArtworkLayer == null ||
             (preparedArtworkLayer.width == 1536 &&
                 preparedArtworkLayer.height == 1536),
       );

  const PrinterStageFrame.standby()
    : crossbarRect = PrinterStageGeometry.crossbarRect,
      leftSliderRect = PrinterStageGeometry.leftSliderRect,
      rightSliderRect = PrinterStageGeometry.rightSliderRect,
      printHeadRect = PrinterStageGeometry.printHeadRect,
      paperFeedOffsetY = 0,
      showPaperGrid = false,
      preparedArtworkLayer = null,
      revealClip = null,
      lampGlow = null,
      lampGlowRect = null;

  final Rect crossbarRect;
  final Rect leftSliderRect;
  final Rect rightSliderRect;
  final Rect printHeadRect;

  /// Positive Y carries the same connected sheet through the curl and beneath
  /// the lower printer body; no visible return curve is introduced.
  final double paperFeedOffsetY;

  /// Diagnostic-only grid overlay, painted by this same application painter.
  final bool showPaperGrid;

  /// One precomposed full-artboard layer; no artwork decode occurs per frame.
  final ui.Image? preparedArtworkLayer;

  /// Optional reveal path in 1536 x 1536 artboard coordinates.
  final ui.Path? revealClip;

  /// Optional preprepared lamp glow; no guessed glow geometry is generated.
  final ui.Image? lampGlow;
  final Rect? lampGlowRect;
}

/// One Canvas renderer for standby and every card profile.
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

  static const Rect _artboardRect = Rect.fromLTWH(0, 0, 1536, 1536);
  static const Rect _topOcclusionRect = Rect.fromLTWH(
    0,
    0,
    1536,
    PrinterPaperSurfaceGrid.topCapY,
  );
  static const Rect _bottomOcclusionRect = Rect.fromLTRB(
    0,
    1436.5,
    1536,
    PrinterPaperSurfaceGrid.bottomCapY,
  );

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

    _draw(canvas, images.environmentWithoutPaper, _artboardRect);

    final paperShader = ui.ImageShader(
      images.paperTexture,
      ui.TileMode.clamp,
      ui.TileMode.clamp,
      Float64List.fromList([
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]),
    );
    canvas.drawVertices(
      PrinterPaperSurfaceGrid.buildVertices(
        feedOffsetY: frame.paperFeedOffsetY,
      ),
      ui.BlendMode.srcOver,
      Paint()
        ..shader = paperShader
        ..filterQuality = FilterQuality.high
        ..isAntiAlias = true,
    );

    if (frame.showPaperGrid) {
      PrinterPaperSurfaceGrid.paintDiagnosticGrid(
        canvas,
        feedOffsetY: frame.paperFeedOffsetY,
      );
    }

    final artwork = frame.preparedArtworkLayer;
    if (artwork != null) {
      canvas.save();
      final revealClip = frame.revealClip;
      if (revealClip != null) {
        canvas.clipPath(revealClip);
      }
      _draw(canvas, artwork, _artboardRect);
      canvas.restore();
    }

    // The unchanged real roller/front housing hides the sheet as it enters.
    canvas.drawImageRect(
      images.environmentWithoutPaper,
      _topOcclusionRect,
      _topOcclusionRect,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.drawImageRect(
      images.environmentWithoutPaper,
      _bottomOcclusionRect,
      _bottomOcclusionRect,
      Paint()..filterQuality = FilterQuality.medium,
    );

    // The transparent slider-bore openings reveal the crossbar beneath them.
    _draw(canvas, images.crossbar, frame.crossbarRect);
    _draw(canvas, images.leftSlider, frame.leftSliderRect);
    _draw(canvas, images.rightSlider, frame.rightSliderRect);

    final lampGlow = frame.lampGlow;
    final lampGlowRect = frame.lampGlowRect;
    if (lampGlow != null && lampGlowRect != null) {
      _draw(canvas, lampGlow, lampGlowRect);
    }

    _draw(canvas, images.printHead, frame.printHeadRect);
    canvas.restore();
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
