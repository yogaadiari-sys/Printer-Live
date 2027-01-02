import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'runtime_asset_archive.dart';

/// Canvas-only artwork illusion. The scene and paper remain static.
class PrinterArtworkToCurl {
  PrinterArtworkToCurl._();

  static const double curlTopY = 1300;
  static const double curlBottomY = 1434;
  static const double bodyMouthY = 150;
  static const double curlCenterX = 768;

  static List<List<ui.Offset>> readSlotQuads(
    RuntimeAssetArchive archive,
    String sheetTemplateId,
  ) {
    if (!RegExp(r'^T[1-6]$').hasMatch(sheetTemplateId)) {
      throw ArgumentError.value(sheetTemplateId, 'sheetTemplateId');
    }
    final mapping = archive.readJson(
      'layout/mapping/PFP_NewPaper_Layout_Mapping_Revision_v3.json',
    );
    final fs = _asMap(mapping['free_small_patterns']);
    final pattern = _asMap(_asMap(fs['patterns'])[sheetTemplateId]);
    final slots = pattern['slots'];
    if (slots is! List || slots.isEmpty) {
      throw FormatException('No V3 slots for $sheetTemplateId.');
    }
    return slots
        .map((item) {
          final raw = _asMap(item)['target_frame_quad_new_background_px'];
          if (raw is! List || raw.length != 4) {
            throw FormatException('Invalid frame quad for $sheetTemplateId.');
          }
          return raw
              .map((point) {
                if (point is! List ||
                    point.length != 2 ||
                    point[0] is! num ||
                    point[1] is! num) {
                  throw FormatException(
                    'Invalid frame point for $sheetTemplateId.',
                  );
                }
                return ui.Offset(
                  (point[0] as num).toDouble(),
                  (point[1] as num).toDouble(),
                );
              })
              .toList(growable: false);
        })
        .toList(growable: false);
  }

  /// Draws a prepared transparent artwork raster. No image decode, layout,
  /// composition or large bitmap allocation occurs while drawing a frame.
  static void draw(
    ui.Canvas canvas,
    ui.Image artwork,
    List<List<ui.Offset>> slotQuads,
    double progress,
  ) {
    final t = progress.clamp(0.0, 1.0).toDouble();
    if (artwork.width != 1536 || artwork.height != 1536 || slotQuads.isEmpty) {
      throw ArgumentError('Expected a 1536² artwork layer and V3 slot quads.');
    }
    if (t == 0) {
      canvas.drawImageRect(
        artwork,
        const ui.Rect.fromLTWH(0, 0, 1536, 1536),
        const ui.Rect.fromLTWH(0, 0, 1536, 1536),
        ui.Paint()
          ..isAntiAlias = true
          ..filterQuality = ui.FilterQuality.high,
      );
      return;
    }

    // Match the paper silhouette in the immutable official background.
    // This clip covers the flat sheet and the visible curl face only.
    final surface = ui.Path()
      ..moveTo(292, 154)
      ..lineTo(1240, 154)
      ..lineTo(1491, 1265)
      ..lineTo(1485, 1340)
      ..lineTo(1458, 1435)
      ..lineTo(78, 1435)
      ..lineTo(51, 1340)
      ..lineTo(45, 1265)
      ..close();
    final sourceRect = const ui.Rect.fromLTWH(0, 0, 1536, 1536);
    final paint = ui.Paint()
      ..isAntiAlias = true
      ..filterQuality = ui.FilterQuality.high;

    canvas.save();
    canvas.clipPath(surface);
    for (var index = 0; index < slotQuads.length; index++) {
      final source = slotQuads[index];
      if (source.length != 4) {
        throw ArgumentError('Each V3 frame needs four corners.');
      }
      final target = index == slotQuads.length - 1
          ? _curlTarget(source)
          : _mouthTarget(source);
      final destination = List<ui.Offset>.generate(
        4,
        (i) => ui.Offset.lerp(source[i], target[i], t)!,
        growable: false,
      );
      canvas.save();
      canvas.transform(_quadTransform(source, destination));
      canvas.clipPath(_path(source));
      canvas.drawImageRect(artwork, sourceRect, sourceRect, paint);
      canvas.restore();
    }
    canvas.restore();
  }

  static List<ui.Offset> _mouthTarget(List<ui.Offset> source) {
    // Every preceding card follows the same continuous paper-feed direction.
    // Keeping one shared displacement field preserves all physical slot gaps;
    // independently converging every card on the mouth caused visible overlap.
    return source
        .map((p) {
          final depth = ((p.dy - 250) / 850).clamp(0.0, 1.0).toDouble();
          final horizontalScale = 0.88 + depth * 0.06;
          final x =
              curlCenterX +
              (p.dx - curlCenterX) * horizontalScale +
              (p.dy - 250) * 0.012;
          final y = 250 + (p.dy - 250) * 0.94 - 850;
          return ui.Offset(x, y);
        })
        .toList(growable: false);
  }

  static List<ui.Offset> _curlTarget(List<ui.Offset> source) {
    final sourceWidth = _bounds(source).width;
    final topHalfWidth = sourceWidth * 0.45;
    final bottomHalfWidth = sourceWidth * 0.40;
    return [
      ui.Offset(curlCenterX - topHalfWidth, curlTopY),
      ui.Offset(curlCenterX + topHalfWidth, curlTopY),
      ui.Offset(curlCenterX + bottomHalfWidth, curlBottomY),
      ui.Offset(curlCenterX - bottomHalfWidth, curlBottomY),
    ];
  }

  static ui.Path _path(List<ui.Offset> q) => ui.Path()
    ..moveTo(q[0].dx, q[0].dy)
    ..lineTo(q[1].dx, q[1].dy)
    ..lineTo(q[2].dx, q[2].dy)
    ..lineTo(q[3].dx, q[3].dy)
    ..close();

  static ui.Rect _bounds(List<ui.Offset> q) {
    var l = double.infinity,
        t = double.infinity,
        r = double.negativeInfinity,
        b = double.negativeInfinity;
    for (final p in q) {
      l = math.min(l, p.dx);
      t = math.min(t, p.dy);
      r = math.max(r, p.dx);
      b = math.max(b, p.dy);
    }
    return ui.Rect.fromLTRB(l, t, r, b);
  }

  static Float64List _quadTransform(List<ui.Offset> src, List<ui.Offset> dst) {
    final a = <List<double>>[];
    for (var i = 0; i < 4; i++) {
      final x = src[i].dx, y = src[i].dy, u = dst[i].dx, v = dst[i].dy;
      a
        ..add([x, y, 1, 0, 0, 0, -u * x, -u * y, u])
        ..add([0, 0, 0, x, y, 1, -v * x, -v * y, v]);
    }
    const n = 8;
    for (var c = 0; c < n; c++) {
      var pivot = c;
      for (var r = c + 1; r < n; r++) {
        if (a[r][c].abs() > a[pivot][c].abs()) pivot = r;
      }
      if (a[pivot][c].abs() < 1e-10)
        throw ArgumentError('Degenerate V3 frame transform.');
      final swap = a[c];
      a[c] = a[pivot];
      a[pivot] = swap;
      final d = a[c][c];
      for (var j = c; j <= n; j++) a[c][j] /= d;
      for (var r = 0; r < n; r++) {
        if (r == c) continue;
        final f = a[r][c];
        for (var j = c; j <= n; j++) a[r][j] -= f * a[c][j];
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

  static Map<String, dynamic> _asMap(Object? v) {
    if (v is Map<String, dynamic>) return v;
    if (v is Map) return Map<String, dynamic>.from(v);
    throw FormatException('Expected an object in V3 mapping.');
  }
}
