import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Material/local-space data for the measured paper surface.
/// The screen nodes are measured from the approved reference image; material
/// nodes form a rectified sheet texture that can be mapped back onto the same
/// surface without first projecting card artwork into screen coordinates.
class PrinterPaperSurfaceMaterialMesh {
  const PrinterPaperSurfaceMaterialMesh({
    required this.materialPositions,
    required this.sourceTextureCoordinates,
    required this.surfacePositions,
    required this.surfaceTextureCoordinates,
    required this.indices,
  });

  final List<ui.Offset> materialPositions;
  final List<ui.Offset> sourceTextureCoordinates;
  final List<ui.Offset> surfacePositions;
  final List<ui.Offset> surfaceTextureCoordinates;
  final List<int> indices;

  ui.Vertices get unwrapVertices => ui.Vertices(
    ui.VertexMode.triangles,
    materialPositions,
    textureCoordinates: sourceTextureCoordinates,
    indices: indices,
  );

  ui.Vertices get surfaceVertices => ui.Vertices(
    ui.VertexMode.triangles,
    surfacePositions,
    textureCoordinates: surfaceTextureCoordinates,
    indices: indices,
  );
}

/// Two cached maps produced from the official paper pixels in material space.
///
/// [baseTexture] retains the fine-frequency paper detail. [illuminationTexture]
/// contains the low-frequency colour, lighting and shadow field. This is an
/// image-domain frequency split, not a claim that physical albedo can be
/// recovered uniquely from one photograph.
class PrinterPaperSurfaceMaterialTextures {
  const PrinterPaperSurfaceMaterialTextures({
    required this.baseTexture,
    required this.illuminationTexture,
  });

  final ui.Image baseTexture;
  final ui.Image illuminationTexture;
}

/// Measured 2D control grid from the user's 1536 x 1536 reference.
/// This is a lightweight Canvas mesh; it is not a 3D renderer or physics model.
class PrinterPaperSurfaceGrid {
  PrinterPaperSurfaceGrid._();

  static const double artboardWidth = 1536;
  static const double artboardHeight = 1536;
  static const int rowCount = 15;
  static const int columnCount = 11;
  static const int cellCount = (rowCount - 1) * (columnCount - 1);
  static const int materialWidth = 1536;
  static const int materialHeight = 1187;

  static const List<double> rowY = [
    250.50,
    320.50,
    396.50,
    476.50,
    560.50,
    653.50,
    749.50,
    854.50,
    967.50,
    1091.50,
    1220.50,
    1298.50,
    1367.50,
    1417.50,
    1436.50,
  ];

  // Each string stores the 11 measured X coordinates for one grid row.
  static const List<String> _encodedRows = [
    '283.88,380.66,476.68,573.46,670.98,768.50,865.52,961.80,1060.06,1157.33,1252.61',
    '267.35,367.53,467.45,567.62,668.06,768.50,868.44,968.11,1068.81,1168.51,1268.17',
    '250.60,354.08,457.56,561.29,664.77,768.25,871.48,974.96,1078.19,1181.41,1285.38',
    '233.61,340.34,447.31,554.30,661.27,768.25,874.73,981.96,1088.68,1195.66,1303.39',
    '214.95,325.36,436.03,546.92,657.59,768.50,878.41,989.32,1100.23,1210.64,1321.81',
    '193.73,308.68,423.14,538.59,653.30,768.50,882.70,997.91,1112.86,1227.57,1342.28',
    '172.05,291.45,410.32,529.49,648.86,768.50,887.14,1006.54,1125.68,1245.05,1364.16',
    '148.46,272.37,396.28,519.68,644.33,768.50,891.91,1015.82,1139.72,1263.89,1388.06',
    '122.68,251.55,380.67,509.28,639.15,768.50,897.11,1026.46,1155.57,1284.68,1413.32',
    '94.59,228.53,363.46,498.13,633.32,768.50,902.68,1037.87,1172.55,1307.73,1441.65',
    '66.36,205.65,346.13,487.23,627.71,768.50,908.60,1049.08,1189.37,1330.04,1470.14',
    '55.10,196.89,339.42,482.95,625.21,768.24,910.50,1052.76,1195.82,1338.35,1480.87',
    '56.89,198.80,340.63,483.46,625.38,767.42,909.04,1050.95,1193.20,1335.61,1478.03',
    '68.38,208.06,347.60,487.41,627.82,767.36,906.18,1046.59,1186.13,1325.94,1466.49',
    '74.62,212.94,351.40,489.59,629.18,767.64,904.82,1044.41,1182.87,1321.06,1460.51',
  ];

  static final List<List<double>> rowX = List<List<double>>.unmodifiable([
    for (final row in _encodedRows)
      List<double>.unmodifiable(row.split(',').map(double.parse)),
  ]);

  static final List<ui.Offset> points = List<ui.Offset>.unmodifiable([
    for (var row = 0; row < rowCount; row++)
      for (var column = 0; column < columnCount; column++)
        ui.Offset(rowX[row][column], rowY[row]),
  ]);

  // Two consistently wound triangles for each of the 140 measured cells.
  static final List<int> triangleIndices = () {
    final result = <int>[];
    for (var row = 0; row < rowCount - 1; row++) {
      for (var column = 0; column < columnCount - 1; column++) {
        final a = row * columnCount + column;
        final b = a + 1;
        final c = a + columnCount;
        final d = c + 1;
        result
          ..add(a)
          ..add(b)
          ..add(c)
          ..add(b)
          ..add(d)
          ..add(c);
      }
    }
    return List<int>.unmodifiable(result);
  }();

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  /// One feed advances material by the measured transition/front-curl span.
  /// This is a normalized geometric position, not a duration or speed.
  static const double maximumFeedTravelPixels = 216.0;

  static double feedOffsetPixels(double progress) {
    if (!progress.isFinite || progress < 0 || progress > 1) {
      throw RangeError.range(progress, 0, 1, 'progress');
    }
    return progress * maximumFeedTravelPixels;
  }

  /// Keeps the measured paper surface in place while the material advances
  /// toward the lower body occlusion. The same cached illumination map remains
  /// screen-anchored, and the original body pixels cover material at the edge.
  static ui.Vertices surfaceVerticesForFeed(double progress) {
    if (progress == 0) return surfaceVertices;
    final offset = feedOffsetPixels(progress);
    return ui.Vertices(
      ui.VertexMode.triangles,
      points,
      textureCoordinates: [
        for (final coordinate in materialPositions)
          ui.Offset(coordinate.dx, coordinate.dy - offset),
      ],
      indices: triangleIndices,
    );
  }

  /// Rectified paper-material coordinates, with equal local-space columns
  /// and rows. The source texture samples the untouched official background.
  static final List<ui.Offset> materialPositions = List<ui.Offset>.unmodifiable(
    [
      for (var row = 0; row < rowCount; row++)
        for (var column = 0; column < columnCount; column++)
          ui.Offset(
            column * (materialWidth - 1) / (columnCount - 1),
            row * (materialHeight - 1) / (rowCount - 1),
          ),
    ],
  );

  /// Builds both directions of the paper material mapping:
  /// source photo -> rectified material image, then material -> screen surface.
  static final PrinterPaperSurfaceMaterialMesh materialMesh =
      PrinterPaperSurfaceMaterialMesh(
        materialPositions: materialPositions,
        sourceTextureCoordinates: points,
        surfacePositions: points,
        surfaceTextureCoordinates: materialPositions,
        indices: triangleIndices,
      );

  /// Prebuilt mesh buffers; created once and reused by every paint.
  static final ui.Vertices unwrapVertices = materialMesh.unwrapVertices;
  static final ui.Vertices surfaceVertices = materialMesh.surfaceVertices;

  /// Converts one measured screen coordinate back to material-local pixels.
  /// This inverse lookup is used later to place artwork in paper space.
  static ui.Offset materialCoordinateAtScreenPoint(ui.Offset point) {
    if (!point.dx.isFinite || !point.dy.isFinite) {
      throw ArgumentError.value(point, 'point');
    }

    for (var index = 0; index < triangleIndices.length; index += 3) {
      final ia = triangleIndices[index];
      final ib = triangleIndices[index + 1];
      final ic = triangleIndices[index + 2];
      final a = points[ia];
      final b = points[ib];
      final c = points[ic];
      final denominator =
          (b.dy - c.dy) * (a.dx - c.dx) + (c.dx - b.dx) * (a.dy - c.dy);
      if (denominator.abs() < 1e-9) continue;

      final wa =
          ((b.dy - c.dy) * (point.dx - c.dx) +
              (c.dx - b.dx) * (point.dy - c.dy)) /
          denominator;
      final wb =
          ((c.dy - a.dy) * (point.dx - c.dx) +
              (a.dx - c.dx) * (point.dy - c.dy)) /
          denominator;
      final wc = 1 - wa - wb;
      const tolerance = 1e-6;
      if (wa < -tolerance || wb < -tolerance || wc < -tolerance) continue;

      final ma = materialPositions[ia];
      final mb = materialPositions[ib];
      final mc = materialPositions[ic];
      return ui.Offset(
        ma.dx * wa + mb.dx * wb + mc.dx * wc,
        ma.dy * wa + mb.dy * wb + mc.dy * wc,
      );
    }

    throw RangeError('Point lies outside the measured paper surface: $point');
  }

  /// Unwraps the paper pixels from the static background into local material
  /// space once. The returned image is cached by PrinterStageImages and reused.
  static Future<ui.Image> prepareMaterialTexture(ui.Image background) async {
    if (background.width != artboardWidth ||
        background.height != artboardHeight) {
      throw ArgumentError.value(
        background,
        'background',
        'Expected the approved 1536 x 1536 background.',
      );
    }

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final shader = ui.ImageShader(
      background,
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
    canvas.drawVertices(
      unwrapVertices,
      ui.BlendMode.src,
      ui.Paint()
        ..shader = shader
        ..filterQuality = ui.FilterQuality.high
        ..isAntiAlias = true,
    );

    final picture = recorder.endRecording();
    try {
      return await picture.toImage(materialWidth, materialHeight);
    } finally {
      picture.dispose();
    }
  }

  /// Encoding midpoint is only storage headroom for the frequency split;
  /// it is not an inferred paper albedo or a measured material colour.
  static const List<int> baseEncodingMidpoint = [220, 210, 190];
  static const double illuminationBlurSigma = 5;

  /// Separates fine paper detail from the low-frequency image appearance once
  /// at asset-load time. Both maps remain in the same rectified material space
  /// and are sampled by the same cached surface mesh.
  static Future<PrinterPaperSurfaceMaterialTextures> prepareMaterialTextures(
    ui.Image background,
  ) async {
    final materialImage = await prepareMaterialTexture(background);
    ui.Image? material = materialImage;
    ui.Image? blurred;
    ui.Image? base;
    ui.Image? illumination;
    try {
      final blurredImage = await _blurMaterialTexture(materialImage);
      blurred = blurredImage;
      final materialData = await materialImage.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      final blurredData = await blurredImage.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      if (materialData == null || blurredData == null) {
        throw StateError('Could not read paper material pixels.');
      }

      final sourcePixels = materialData.buffer.asUint8List(
        materialData.offsetInBytes,
        materialData.lengthInBytes,
      );
      final blurredPixels = blurredData.buffer.asUint8List(
        blurredData.offsetInBytes,
        blurredData.lengthInBytes,
      );

      // The pixel buffers are independent snapshots. Release their source
      // images before decoding the two output maps to reduce peak GPU memory.
      materialImage.dispose();
      material = null;
      blurredImage.dispose();
      blurred = null;

      {
        final basePixels = Uint8List(sourcePixels.length);
        for (var offset = 0; offset < sourcePixels.length; offset += 4) {
          for (var channel = 0; channel < 3; channel++) {
            final lowFrequency = blurredPixels[offset + channel];
            final denominator = lowFrequency == 0 ? 1 : lowFrequency;
            basePixels[offset + channel] =
                (sourcePixels[offset + channel] *
                        baseEncodingMidpoint[channel] /
                        denominator)
                    .round()
                    .clamp(0, 255)
                    .toInt();
          }
          // Both factor maps stay opaque. The projected mesh and its boundary
          // clip provide edge coverage exactly once during composition.
          basePixels[offset + 3] = 255;
        }
        final baseImage = await _decodeMaterialPixels(basePixels);
        base = baseImage;
      }

      {
        final illuminationPixels = Uint8List(blurredPixels.length);
        for (var offset = 0; offset < blurredPixels.length; offset += 4) {
          illuminationPixels[offset] = blurredPixels[offset];
          illuminationPixels[offset + 1] = blurredPixels[offset + 1];
          illuminationPixels[offset + 2] = blurredPixels[offset + 2];
          illuminationPixels[offset + 3] = 255;
        }
        final illuminationImage = await _decodeMaterialPixels(
          illuminationPixels,
        );
        illumination = illuminationImage;
      }

      final baseImage = base;
      final illuminationImage = illumination;
      final result = PrinterPaperSurfaceMaterialTextures(
        baseTexture: baseImage,
        illuminationTexture: illuminationImage,
      );
      base = null;
      illumination = null;
      return result;
    } finally {
      material?.dispose();
      blurred?.dispose();
      base?.dispose();
      illumination?.dispose();
    }
  }

  static Future<ui.Image> _blurMaterialTexture(ui.Image source) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final bounds = ui.Rect.fromLTWH(
      0,
      0,
      materialWidth.toDouble(),
      materialHeight.toDouble(),
    );
    canvas.saveLayer(
      bounds,
      ui.Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: illuminationBlurSigma,
          sigmaY: illuminationBlurSigma,
          tileMode: ui.TileMode.clamp,
        ),
    );
    canvas.drawImage(
      source,
      ui.Offset.zero,
      ui.Paint()..filterQuality = ui.FilterQuality.none,
    );
    canvas.restore();
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(materialWidth, materialHeight);
    } finally {
      picture.dispose();
    }
  }

  static Future<ui.Image> _decodeMaterialPixels(Uint8List pixels) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      pixels,
      materialWidth,
      materialHeight,
      ui.PixelFormat.rgba8888,
      completer.complete,
      rowBytes: materialWidth * 4,
    );
    return completer.future;
  }

  /// Bilinear lookup using normalized paper-material coordinates.
  static ui.Offset pointAt({required double u, required double v}) {
    if (!u.isFinite || u < 0 || u > 1) {
      throw RangeError.range(u, 0, 1, 'u');
    }
    if (!v.isFinite || v < 0 || v > 1) {
      throw RangeError.range(v, 0, 1, 'v');
    }

    final rowPosition = v * (rowCount - 1);
    final rowFloor = rowPosition.floor();
    final row = rowFloor < rowCount - 1 ? rowFloor : rowCount - 2;
    final rowT = rowPosition - row;

    final columnPosition = u * (columnCount - 1);
    final columnFloor = columnPosition.floor();
    final column = columnFloor < columnCount - 1
        ? columnFloor
        : columnCount - 2;
    final columnT = columnPosition - column;

    final topX = _lerp(rowX[row][column], rowX[row][column + 1], columnT);
    final bottomX = _lerp(
      rowX[row + 1][column],
      rowX[row + 1][column + 1],
      columnT,
    );
    return ui.Offset(
      _lerp(topX, bottomX, rowT),
      _lerp(rowY[row], rowY[row + 1], rowT),
    );
  }

  /// Measured closed outline, cached once for the renderer.
  static final ui.Path boundaryPath = _buildBoundaryPath();

  static ui.Path _buildBoundaryPath() {
    final path = ui.Path()..moveTo(rowX[0][0], rowY[0]);
    for (var row = 1; row < rowCount; row++) {
      path.lineTo(rowX[row][0], rowY[row]);
    }
    for (var column = 1; column < columnCount; column++) {
      path.lineTo(rowX[rowCount - 1][column], rowY[rowCount - 1]);
    }
    for (var row = rowCount - 2; row >= 0; row--) {
      path.lineTo(rowX[row][columnCount - 1], rowY[row]);
    }
    return path..close();
  }

  /// Exports the measured grid over the approved static background for review.
  static void paintDiagnosticGrid(
    ui.Canvas canvas, {
    double feedProgress = 0,
  }) {
    final offset = feedOffsetPixels(feedProgress);
    final horizontal = ui.Paint()
      ..color = const ui.Color(0xFFE84436)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 2
      ..isAntiAlias = true;
    final vertical = ui.Paint()
      ..color = const ui.Color(0xFF1769E8)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 2
      ..isAntiAlias = true;

    // Material rows travel down the measured surface. Rows passing the
    // lower body boundary leave the visible sheet instead of folding back.
    for (var row = 0; row < rowCount; row++) {
      final materialY = materialPositions[row * columnCount].dy;
      final screenY = materialY + offset;
      if (screenY > materialHeight - 1) continue;
      final v = screenY / (materialHeight - 1);
      final first = pointAt(u: 0, v: v);
      final path = ui.Path()..moveTo(first.dx, first.dy);
      for (var column = 1; column < columnCount; column++) {
        final point = pointAt(
          u: column / (columnCount - 1),
          v: v,
        );
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, horizontal);
    }

    // Width-direction markers share the material motion. The entering top
    // band stays unmarked; columns end as they pass behind the lower body.
    for (var column = 0; column < columnCount; column++) {
      final u = column / (columnCount - 1);
      final firstV = offset / (materialHeight - 1);
      final first = pointAt(u: u, v: firstV);
      final path = ui.Path()..moveTo(first.dx, first.dy);
      for (var row = 1; row < rowCount; row++) {
        final materialY = materialPositions[row * columnCount].dy;
        final screenY = materialY + offset;
        if (screenY > materialHeight - 1) break;
        final point = pointAt(
          u: u,
          v: screenY / (materialHeight - 1),
        );
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, vertical);
    }
  }
}
