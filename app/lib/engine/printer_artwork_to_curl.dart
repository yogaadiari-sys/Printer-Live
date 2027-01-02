import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'runtime_asset_archive.dart';

/// Applies one continuous surface mapping to the complete sheet artwork.
///
/// The source is one precomposed 1536 x 1536 raster containing every card in
/// its approved T1-T6 slot. Cards are never transformed or selected
/// individually. A moving fold boundary carries the lower portion of the
/// sheet toward the stationary curl; the band at the fold is foreshortened
/// onto the curl face, while artwork beyond that band is naturally occluded.
class PrinterArtworkToCurl {
  PrinterArtworkToCurl._();

  static const double flatToCurlY = 1260;
  static const double finalFoldSourceY = 250;
  static const double initialFoldSourceY = flatToCurlY;
  static const double curlSourceSpan = 350;
  static const double curlBottomY = 1435;
  static const double paperCenterX = 768;
  static const double paperWidthScaleAtBottom = 0.955;

  static int readSlotCount(
    RuntimeAssetArchive archive,
    String sheetTemplateId,
  ) {
    if (!RegExp(r'^T[1-6]  static const ui.Rect _artboard = ui.Rect.fromLTWH(0, 0, 1536, 1536);

  /// Shared mapping for any artwork point on the sheet.
  ///
  /// At progress 0 the sheet is unchanged. As progress approaches 1, the
  /// fold advances from the lower edge toward the upper rows. The upper
  /// template rows are carried onto the curl face; rows below them pass
  /// underneath the curl and become invisible. This depends only on sheet
  /// coordinates, never card identity or slot order.
  static ui.Offset? mapSheetPoint(ui.Offset source, double progress) {
    final t = _ease(progress);
    final foldY =
        initialFoldSourceY - (initialFoldSourceY - finalFoldSourceY) * t;
    final feedOffset = flatToCurlY - foldY;

    if (source.dy <= foldY) {
      return ui.Offset(source.dx, source.dy + feedOffset);
    }

    final curlEndSourceY = foldY + curlSourceSpan;
    if (source.dy > curlEndSourceY) return null;

    final v = ((source.dy - foldY) / curlSourceSpan)
        .clamp(0.0, 1.0)
        .toDouble();
    final arc = 0.65 * v + 0.35 * math.sin(v * math.pi / 2);
    final sideCompression =
        1 - (1 - paperWidthScaleAtBottom) * math.sin(v * math.pi / 2);

    return ui.Offset(
      paperCenterX + (source.dx - paperCenterX) * sideCompression,
      flatToCurlY + (curlBottomY - flatToCurlY) * arc,
    );
  }

  /// Draws the complete precomposed sheet as one surface.
  ///
  /// The 32 horizontal strips are only tessellation bands of the same full
  /// raster. They share one continuous point mapping and do not correspond to
  /// card boundaries or template slots.
  static void draw(
    ui.Canvas canvas,
    ui.Image artwork,
    double progress,
  ) {
    if (artwork.width != 1536 || artwork.height != 1536) {
      throw ArgumentError('Expected one complete 1536² sheet artwork raster.');
    }

    final p = progress.clamp(0.0, 1.0).toDouble();
    final surface = _paperSurface();
    final paint = ui.Paint()
      ..isAntiAlias = true
      ..filterQuality = ui.FilterQuality.high;

    if (p == 0) {
      canvas.save();
      canvas.clipPath(surface);
      canvas.drawImageRect(artwork, _artboard, _artboard, paint);
      canvas.restore();
      return;
    }

    final t = _ease(p);
    final foldY =
        initialFoldSourceY - (initialFoldSourceY - finalFoldSourceY) * t;
    final feedOffset = flatToCurlY - foldY;

    canvas.save();
    canvas.clipPath(surface);

    // Flat portion: the whole raster translates together, clipped at the
    // moving fold line. This preserves all approved slot positions/gaps.
    canvas.save();
    canvas.clipRect(
      const ui.Rect.fromLTWH(0, 0, 1536, flatToCurlY),
    );
    canvas.translate(0, feedOffset);
    canvas.drawImageRect(artwork, _artboard, _artboard, paint);
    canvas.restore();

    // Curl portion: tessellate the same raster into horizontal bands. Every
    // band uses the same global surface function. No card-specific geometry,
    // transform, scale, or final-slot branch exists here.
    for (var band = 0; band < _curlBands; band++) {
      final sourceTop =
          foldY + curlSourceSpan * band / _curlBands;
      final sourceBottom =
          foldY + curlSourceSpan * (band + 1) / _curlBands;
      final clippedTop = sourceTop.clamp(0.0, 1536.0).toDouble();
      final clippedBottom = sourceBottom.clamp(0.0, 1536.0).toDouble();
      if (clippedBottom <= clippedTop) continue;

      final source = <ui.Offset>[
        ui.Offset(0, clippedTop),
        ui.Offset(1536, clippedTop),
        ui.Offset(1536, clippedBottom),
        ui.Offset(0, clippedBottom),
      ];
      final topLeft = mapSheetPoint(ui.Offset(0, clippedTop), p)!;
      final topRight = mapSheetPoint(ui.Offset(1536, clippedTop), p)!;
      final bottomRight = mapSheetPoint(ui.Offset(1536, clippedBottom), p)!;
      final bottomLeft = mapSheetPoint(ui.Offset(0, clippedBottom), p)!;
      final destination = <ui.Offset>[
        topLeft,
        topRight,
        bottomRight,
        bottomLeft,
      ];

      final sourceRect = ui.Rect.fromLTRB(
        0,
        clippedTop,
        1536,
        clippedBottom,
      );

      canvas.save();
      canvas.transform(_quadTransform(source, destination));
      canvas.drawImageRect(artwork, sourceRect, sourceRect, paint);
      canvas.restore();
    }

    canvas.restore();
  }

  static double _ease(double progress) {
    final t = progress.clamp(0.0, 1.0).toDouble();
    return t * t * (3 - 2 * t);
  }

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
).hasMatch(sheetTemplateId)) {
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

  static const int _curlBands = 32;
  static const ui.Rect _artboard = ui.Rect.fromLTWH(0, 0, 1536, 1536);

  /// Shared mapping for any artwork point on the sheet.
  ///
  /// At progress 0 the sheet is unchanged. As progress approaches 1, the
  /// fold advances from the lower edge toward the upper rows. The upper
  /// template rows are carried onto the curl face; rows below them pass
  /// underneath the curl and become invisible. This depends only on sheet
  /// coordinates, never card identity or slot order.
  static ui.Offset? mapSheetPoint(ui.Offset source, double progress) {
    final t = _ease(progress);
    final foldY =
        initialFoldSourceY - (initialFoldSourceY - finalFoldSourceY) * t;
    final feedOffset = flatToCurlY - foldY;

    if (source.dy <= foldY) {
      return ui.Offset(source.dx, source.dy + feedOffset);
    }

    final curlEndSourceY = foldY + curlSourceSpan;
    if (source.dy > curlEndSourceY) return null;

    final v = ((source.dy - foldY) / curlSourceSpan)
        .clamp(0.0, 1.0)
        .toDouble();
    final arc = 0.65 * v + 0.35 * math.sin(v * math.pi / 2);
    final sideCompression =
        1 - (1 - paperWidthScaleAtBottom) * math.sin(v * math.pi / 2);

    return ui.Offset(
      paperCenterX + (source.dx - paperCenterX) * sideCompression,
      flatToCurlY + (curlBottomY - flatToCurlY) * arc,
    );
  }

  /// Draws the complete precomposed sheet as one surface.
  ///
  /// The 32 horizontal strips are only tessellation bands of the same full
  /// raster. They share one continuous point mapping and do not correspond to
  /// card boundaries or template slots.
  static void draw(
    ui.Canvas canvas,
    ui.Image artwork,
    double progress,
  ) {
    if (artwork.width != 1536 || artwork.height != 1536) {
      throw ArgumentError('Expected one complete 1536² sheet artwork raster.');
    }

    final p = progress.clamp(0.0, 1.0).toDouble();
    final surface = _paperSurface();
    final paint = ui.Paint()
      ..isAntiAlias = true
      ..filterQuality = ui.FilterQuality.high;

    if (p == 0) {
      canvas.save();
      canvas.clipPath(surface);
      canvas.drawImageRect(artwork, _artboard, _artboard, paint);
      canvas.restore();
      return;
    }

    final t = _ease(p);
    final foldY =
        initialFoldSourceY - (initialFoldSourceY - finalFoldSourceY) * t;
    final feedOffset = flatToCurlY - foldY;

    canvas.save();
    canvas.clipPath(surface);

    // Flat portion: the whole raster translates together, clipped at the
    // moving fold line. This preserves all approved slot positions/gaps.
    canvas.save();
    canvas.clipRect(
      const ui.Rect.fromLTWH(0, 0, 1536, flatToCurlY),
    );
    canvas.translate(0, feedOffset);
    canvas.drawImageRect(artwork, _artboard, _artboard, paint);
    canvas.restore();

    // Curl portion: tessellate the same raster into horizontal bands. Every
    // band uses the same global surface function. No card-specific geometry,
    // transform, scale, or final-slot branch exists here.
    for (var band = 0; band < _curlBands; band++) {
      final sourceTop =
          foldY + curlSourceSpan * band / _curlBands;
      final sourceBottom =
          foldY + curlSourceSpan * (band + 1) / _curlBands;
      final clippedTop = sourceTop.clamp(0.0, 1536.0).toDouble();
      final clippedBottom = sourceBottom.clamp(0.0, 1536.0).toDouble();
      if (clippedBottom <= clippedTop) continue;

      final source = <ui.Offset>[
        ui.Offset(0, clippedTop),
        ui.Offset(1536, clippedTop),
        ui.Offset(1536, clippedBottom),
        ui.Offset(0, clippedBottom),
      ];
      final topLeft = mapSheetPoint(ui.Offset(0, clippedTop), p)!;
      final topRight = mapSheetPoint(ui.Offset(1536, clippedTop), p)!;
      final bottomRight = mapSheetPoint(ui.Offset(1536, clippedBottom), p)!;
      final bottomLeft = mapSheetPoint(ui.Offset(0, clippedBottom), p)!;
      final destination = <ui.Offset>[
        topLeft,
        topRight,
        bottomRight,
        bottomLeft,
      ];

      final sourceRect = ui.Rect.fromLTRB(
        0,
        clippedTop,
        1536,
        clippedBottom,
      );

      canvas.save();
      canvas.transform(_quadTransform(source, destination));
      canvas.drawImageRect(artwork, sourceRect, sourceRect, paint);
      canvas.restore();
    }

    canvas.restore();
  }

  static double _ease(double progress) {
    final t = progress.clamp(0.0, 1.0).toDouble();
    return t * t * (3 - 2 * t);
  }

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
