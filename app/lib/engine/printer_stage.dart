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

  static const bool standbyLampEnabled = false;

  static Offset mapAnchor({
    required Rect destination,
    required Size sourceSize,
    required Offset sourceAnchor,
  }) =>
      Offset(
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
    required this.crossbar,
    required this.leftSlider,
    required this.rightSlider,
    required this.printHead,
  });

  final ui.Image background;
  final ui.Image crossbar;
  final ui.Image leftSlider;
  final ui.Image rightSlider;
  final ui.Image printHead;

  static Future<PrinterStageImages> load(
    RuntimeAssetArchive archive,
  ) async {
    final images = await Future.wait<ui.Image>([
      archive.decodeImage(
        'background/PFP_Printer_Static_Background_With_Paper.png',
      ),
      archive.decodeImage('mechanism/01_crossbar.png'),
      archive.decodeImage('mechanism/02_slider_left.png'),
      archive.decodeImage('mechanism/03_slider_right.png'),
      archive.decodeImage('mechanism/04_print_head.png'),
    ]);
    return PrinterStageImages(
      background: images[0],
      crossbar: images[1],
      leftSlider: images[2],
      rightSlider: images[3],
      printHead: images[4],
    );
  }

  void dispose() {
    background.dispose();
    crossbar.dispose();
    leftSlider.dispose();
    rightSlider.dispose();
    printHead.dispose();
  }
}

/// Static standby stage. Paper, curl and rails stay baked into the background.
class PrinterStage extends StatelessWidget {
  const PrinterStage({
    super.key,
    required this.images,
  });

  final PrinterStageImages images;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _PrinterStagePainter(images),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _PrinterStagePainter extends CustomPainter {
  const _PrinterStagePainter(this.images);

  final PrinterStageImages images;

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

    _draw(canvas, images.background, const Rect.fromLTWH(0, 0, 1536, 1536));
    // Bar is behind the slider housings; the printhead is the front assembly.
    _draw(canvas, images.crossbar, PrinterStageGeometry.crossbarRect);
    _draw(canvas, images.leftSlider, PrinterStageGeometry.leftSliderRect);
    _draw(canvas, images.rightSlider, PrinterStageGeometry.rightSliderRect);
    _draw(canvas, images.printHead, PrinterStageGeometry.printHeadRect);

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
      !identical(images, oldDelegate.images);
}
