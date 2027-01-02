import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'runtime_asset_archive.dart';

/// Feeds one precomposed Free/Small sheet across the paper plane and around
/// the fixed front curl shown in the approved printer background.
///
/// The input is one 1536 x 1536 raster containing every card in its approved
/// T1-T6 slot. Source points are first converted from stage coordinates into
/// normalized coordinates on the paper plane. One common feed displacement
/// is then applied to that sheet coordinate, and the result is projected back
/// through the same paper perspective or onto the front curl. Card identity
/// and slot geometry are never consulted by this renderer.
class PrinterArtworkToCurl {
  PrinterArtworkToCurl._();

  // Corners of the visible flat paper plane in the approved 1536 x 1536
  // background. The lower pair is the tangent where the sheet enters the curl.
  static const double _paperBottomLeftX = 49.92;
  static const double _paperBottomRightX = 1484.73;
  static const double _paperTangentY = 1280.0;

  // The fixed visible curl face in the approved background.
  static const double _curlBottomY = 1435.0;
  static const double _curlLeftAtBottom = 70.0;
  static const double _curlRightAtBottom = 1466.0;

  // The tangent slope is matched to the flat-plane projective derivative.
  // At the final feed position, the upper template row remains partially
  // visible on this face while the lower rows have passed behind the body.
  static const double _curlSheetDepth = 0.16;
  static const double _maximumFeedDistance = 0.98;

  // Horizontal bands tessellate the same sheet surface. They are not card
  // regions; finer bands keep the nonlinear curl projection visually smooth.
  static const int _surfaceBands = 96;
  static const double _stageWidth = 1536.0;
  static const double _stageHeight = 1536.0;
  static const ui.Rect _artboard = ui.Rect.fromLTWH(
    0,
    0,
    _stageWidth,
    _stageHeight,
  );

  // Homography mapping normalized paper coordinates (u,v) to stage pixels.
  // It is derived from the four corners above, rather than using a screen-space
  // vertical translation. The denominator is independent of u for this
  // trapezoidal paper plane, so each horizontal raster band remains a quad.
  static const double _h00 = 970.089965820312;
  static const double _h01 = -248.628574439152;
  static const double _h02 = 282.380004882812;
  static const double _h10 = 615.421325170668;
  static const double _h11 = 250.0;
  static const double _h20 = -0.32388958971;

  // Inverse homography: stage pixels -> normalized paper coordinates.
  static const double _i00 = 0.001030832227;
  static const double _i01 = 0.000232647831;
  static const double _i02 = -0.34924836721;
  static const double _i11 = 0.001435969291;
  static const double _i12 = -0.358992322715;
  static const double _i21 = 0.000465095504;
  static const double _i22 = 0.883726123887;

  // Exact tangent derivatives of the paper-plane homography at v=1.
  static const double _tangentDxLeft = -343.81959393;
  static const double _tangentDxRight = 343.52378876;
  static const double _tangentDy = 1523.41982071;

  /// Reads only the number of slots needed to compose a complete test sheet.
  /// Slot coordinates are never passed to or used by the curl renderer.
  static int readSlotCount(
    RuntimeAssetArchive archive,
    String sheetTemplateId,
  ) {
    if (!RegExp(r'^T[1-6]$').hasMatch(sheetTemplateId)) {
      throw ArgumentError.value(sheetTemplateId, 'sheetTemplateId');
    }
    final mapping = archive.readJson(
      'layout/mapping/PFP_NewPaper_Layout_Mapping_Revision_v3.json',
    );
    final freeSmall = _asMap(mapping['free_small_patterns']);
    final patterns = _asMap(freeSmall['patterns']);
    final pattern = _asMap(patterns[sheetTemplateId]);
    final slots = pattern['slots'];
    if (slots is! List || slots.isEmpty) {
      throw FormatException('No V3 slots for $sheetTemplateId.');
    }
    return slots.length;
  }

  /// Maps one point from the original sheet raster onto the fixed paper/curl.
  ///
  /// The feed happens in normalized paper coordinates. Consequently the same
  /// point on the sheet grows naturally as it approaches the wider front of
  /// the paper, then follows the curl curve. The point is null only after it
  /// has passed behind the visible front roll.
  static ui.Offset? mapSheetPoint(ui.Offset source, double progress) {
    final t = _ease(progress);
    if (t == 0) return source;

    final paperPoint = _stageToPaper(source);
    final u = paperPoint.dx;
    final movedV = paperPoint.dy + _maximumFeedDistance * t;

    if (movedV < 0) return null;
    if (movedV <= 1) return _paperToStage(u, movedV);
    if (movedV > 1 + _curlSheetDepth + 1e-7) return null;

    return _paperToCurl(u, (movedV - 1) / _curlSheetDepth);
  }

  /// Draws the whole transparent artwork raster as one continuous surface.
  /// The background, paper/curl image, printer and mechanism remain stationary.
  static void draw(ui.Canvas canvas, ui.Image artwork, double progress) {
    if (artwork.width != 1536 || artwork.height != 1536) {
      throw ArgumentError('Expected one complete 1536² sheet artwork raster.');
    }

    final p = progress.clamp(0.0, 1.0).toDouble();
    final surface = _paperSurface();
    final paint = ui.Paint()
      ..isAntiAlias = true
      ..filterQuality = ui.FilterQuality.high;

    canvas.save();
    canvas.clipPath(surface);

    if (p == 0) {
      canvas.drawImageRect(artwork, _artboard, _artboard, paint);
      canvas.restore();
      return;
    }

    final feed = _maximumFeedDistance * _ease(p);
    final maximumVisiblePaperV = 1 + _curlSheetDepth - feed;
    final maximumVisibleSourceY = _paperToStage(
      0.5,
      maximumVisiblePaperV,
    ).dy;
    final sourceEndY = math
        .min(_stageHeight, maximumVisibleSourceY - 0.001)
        .toDouble();
    if (sourceEndY <= 0) {
      canvas.restore();
      return;
    }

    final bandHeight = _stageHeight / _surfaceBands;
    for (var band = 0; band < _surfaceBands; band++) {
      final sourceTop = band * bandHeight;
      if (sourceTop >= sourceEndY) break;
      final sourceBottom = math
          .min(sourceTop + bandHeight, sourceEndY)
          .toDouble();
      if (sourceBottom - sourceTop < 0.01) continue;

      final sourceQuad = <ui.Offset>[
        ui.Offset(0, sourceTop),
        ui.Offset(_stageWidth, sourceTop),
        ui.Offset(_stageWidth, sourceBottom),
        ui.Offset(0, sourceBottom),
      ];
      final mapped = sourceQuad
          .map((point) => mapSheetPoint(point, p))
          .toList(growable: false);
      if (mapped.any((point) => point == null)) continue;
      final destinationQuad = mapped.cast<ui.Offset>();

      final sourceRect = ui.Rect.fromLTRB(
        0,
        sourceTop,
        _stageWidth,
        sourceBottom,
      );
      canvas.save();
      canvas.transform(_quadTransform(sourceQuad, destinationQuad));
      canvas.drawImageRect(artwork, sourceRect, sourceRect, paint);
      canvas.restore();
    }

    canvas.restore();
  }

  static ui.Offset _stageToPaper(ui.Offset point) {
    final denominator = _i21 * point.dy + _i22;
    final u = (_i00 * point.dx + _i01 * point.dy + _i02) / denominator;
    final v = (_i11 * point.dy + _i12) / denominator;
    return ui.Offset(u, v);
  }

  static ui.Offset _paperToStage(double u, double v) {
    final denominator = 1 + _h20 * v;
    final x = (_h00 * u + _h01 * v + _h02) / denominator;
    final y = (_h10 * v + _h11) / denominator;
    return ui.Offset(x, y);
  }

  /// Hermite surface: position and first derivative match the flat paper at
  /// the tangent, then smoothly flatten at the visible lower edge of the curl.
  static ui.Offset _paperToCurl(double u, double amount) {
    final c = amount.clamp(0.0, 1.0).toDouble();
    final c2 = c * c;
    final c3 = c2 * c;
    final h00 = 2 * c3 - 3 * c2 + 1;
    final h10 = c3 - 2 * c2 + c;
    final h01 = -2 * c3 + 3 * c2;

    final y =
        h00 * _paperTangentY +
        h10 * _curlSheetDepth * _tangentDy +
        h01 * _curlBottomY;
    final left =
        h00 * _paperBottomLeftX +
        h10 * _curlSheetDepth * _tangentDxLeft +
        h01 * _curlLeftAtBottom;
    final right =
        h00 * _paperBottomRightX +
        h10 * _curlSheetDepth * _tangentDxRight +
        h01 * _curlRightAtBottom;
    return ui.Offset(left + (right - left) * u, y);
  }

  static double _ease(double progress) {
    final t = progress.clamp(0.0, 1.0).toDouble();
    return t * t * (3 - 2 * t);
  }

  /// Physical paper mask follows the exact visible paper/curl silhouette in
  /// the static background. Only the artwork texture moves over this mask.
  static ui.Path _paperSurface() => ui.Path()
    ..moveTo(292, 154)
    ..lineTo(1240, 154)
    ..lineTo(1491, 1265)
    ..lineTo(1485, 1340)
    ..lineTo(1458, 1435)
    ..lineTo(78, 1435)
    ..lineTo(51, 1340)
    ..lineTo(45, 1265)
    ..close();

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw FormatException('Expected an object in V3 mapping.');
  }

  static Float64List _quadTransform(
    List<ui.Offset> source,
    List<ui.Offset> destination,
  ) {
    final a = <List<double>>[];
    for (var i = 0; i < 4; i++) {
      final x = source[i].dx;
      final y = source[i].dy;
      final u = destination[i].dx;
      final v = destination[i].dy;
      a
        ..add([x, y, 1, 0, 0, 0, -u * x, -u * y, u])
        ..add([0, 0, 0, x, y, 1, -v * x, -v * y, v]);
    }

    const n = 8;
    for (var column = 0; column < n; column++) {
      var pivot = column;
      for (var row = column + 1; row < n; row++) {
        if (a[row][column].abs() > a[pivot][column].abs()) {
          pivot = row;
        }
      }
      if (a[pivot][column].abs() < 1e-10) {
        throw ArgumentError('Degenerate sheet-surface band transform.');
      }

      final swap = a[column];
      a[column] = a[pivot];
      a[pivot] = swap;

      final divisor = a[column][column];
      for (var entry = column; entry <= n; entry++) {
        a[column][entry] /= divisor;
      }
      for (var row = 0; row < n; row++) {
        if (row == column) continue;
        final factor = a[row][column];
        for (var entry = column; entry <= n; entry++) {
          a[row][entry] -= factor * a[column][entry];
        }
      }
    }

    final h = List<double>.generate(n, (i) => a[i][n]);
    return Float64List.fromList([
      h[0],
      h[3],
      0,
      h[6],
      h[1],
      h[4],
      0,
      h[7],
      0,
      0,
      1,
      0,
      h[2],
      h[5],
      0,
      1,
    ]);
  }
}
