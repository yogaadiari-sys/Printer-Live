import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'printer_paper_surface_grid.dart';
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
    required this.background,
    this.paperMaterialTexture,
    this.paperMaterialShader,
    required this.crossbar,
    required this.leftSlider,
    required this.rightSlider,
    required this.printHead,
  });

  final ui.Image background;
  final ui.Image? paperMaterialTexture;
  final ui.Shader? paperMaterialShader;
  final ui.Image crossbar;
  final ui.Image leftSlider;
  final ui.Image rightSlider;
  final ui.Image printHead;

  static Future<PrinterStageImages> load(RuntimeAssetArchive archive) async {
    final images = await Future.wait<ui.Image>([
      archive.decodeImage(
        'background/PFP_Printer_Static_Background_With_Paper.png',
      ),
      archive.decodeImage('mechanism/01_crossbar.png'),
      archive.decodeImage('mechanism/02_slider_left.png'),
      archive.decodeImage('mechanism/03_slider_right.png'),
      archive.decodeImage('mechanism/04_print_head.png'),
    ]);
    ui.Image? paperMaterial;
    try {
      final paperTexture = await PrinterPaperSurfaceGrid.prepareMaterialTexture(
        images[0],
      );
      paperMaterial = paperTexture;
      final shader = ui.ImageShader(
        paperTexture,
        ui.TileMode.decal,
        ui.TileMode.decal,
        Float64List.fromList(const <double>[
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
      return PrinterStageImages(
        background: images[0],
        paperMaterialTexture: paperTexture,
        paperMaterialShader: shader,
        crossbar: images[1],
        leftSlider: images[2],
        rightSlider: images[3],
        printHead: images[4],
      );
    } catch (_) {
      paperMaterial?.dispose();
      for (final image in images) {
        image.dispose();
      }
      rethrow;
    }
  }

  void dispose() {
    background.dispose();
    paperMaterialTexture?.dispose();
    crossbar.dispose();
    leftSlider.dispose();
    rightSlider.dispose();
    printHead.dispose();
  }
}

/// One immutable set of inputs for the single Canvas painter.
///
/// [preparedArtworkLayer] is a legacy artboard-space overlay for older paths.
/// It must not be used for Task 1's paper-surface-first artwork path; that path
/// must compose into local paper-material coordinates and use the paper mesh.
/// [revealClip] is expressed in artboard coordinates. The caller owns the
/// lifetime of all supplied images and paths.
class PrinterStageFrame {
  PrinterStageFrame({
    required this.crossbarRect,
    required this.leftSliderRect,
    required this.rightSliderRect,
    required this.printHeadRect,
    this.preparedArtworkLayer,
    this.revealClip,
    this.showPaperSurfaceDiagnosticGrid = false,
    this.lampGlow,
    this.lampGlowRect,
  }) : assert(
         preparedArtworkLayer == null ||
             (preparedArtworkLayer.width == 1536 &&
                 preparedArtworkLayer.height == 1536),
       );

  const PrinterStageFrame.standby({this.showPaperSurfaceDiagnosticGrid = false})
    : crossbarRect = PrinterStageGeometry.crossbarRect,
      leftSliderRect = PrinterStageGeometry.leftSliderRect,
      rightSliderRect = PrinterStageGeometry.rightSliderRect,
      printHeadRect = PrinterStageGeometry.printHeadRect,
      preparedArtworkLayer = null,
      revealClip = null,
      lampGlow = null,
      lampGlowRect = null;

  final Rect crossbarRect;
  final Rect leftSliderRect;
  final Rect rightSliderRect;
  final Rect printHeadRect;

  /// One precomposed full-artboard layer; no artwork decode occurs per frame.
  final ui.Image? preparedArtworkLayer;

  /// Optional reveal path in 1536 x 1536 artboard coordinates.
  final ui.Path? revealClip;

  /// Debug-only grid overlay; uses the same runtime painter and surface mesh.
  final bool showPaperSurfaceDiagnosticGrid;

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
        painter: PrinterStagePainter(images, frame),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class PrinterStagePainter extends CustomPainter {
  const PrinterStagePainter(this.images, this.frame);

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

    // The paper surface is reconstructed from the approved background into
    // a rectified material texture once at load, then projected back by this
    // measured mesh. Synthetic engine tests may omit this optional material.
    final paperShader = images.paperMaterialShader;
    if (paperShader != null) {
      canvas.save();
      canvas.clipPath(PrinterPaperSurfaceGrid.boundaryPath);
      canvas.drawVertices(
        PrinterPaperSurfaceGrid.surfaceVertices,
        ui.BlendMode.srcOver,
        ui.Paint()
          ..shader = paperShader
          ..filterQuality = ui.FilterQuality.high
          ..isAntiAlias = true,
      );
      canvas.restore();
    }

    if (frame.showPaperSurfaceDiagnosticGrid) {
      PrinterPaperSurfaceGrid.paintDiagnosticGrid(canvas);
    }

    final artwork = frame.preparedArtworkLayer;
    if (artwork != null) {
      canvas.save();
      final revealClip = frame.revealClip;
      if (revealClip != null) {
        canvas.clipPath(revealClip);
      }
      _draw(canvas, artwork, artboardRect);
      canvas.restore();
    }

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
  bool shouldRepaint(covariant PrinterStagePainter oldDelegate) =>
      !identical(images, oldDelegate.images) ||
      !identical(frame, oldDelegate.frame);
}
