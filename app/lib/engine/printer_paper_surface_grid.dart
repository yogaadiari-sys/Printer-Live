import 'dart:ui' as ui;

/// Measured 2D control grid from the user's 1536 x 1536 reference.
/// This is a lightweight Canvas mesh; it is not a 3D renderer or physics model.
class PrinterPaperSurfaceGrid {
  PrinterPaperSurfaceGrid._();

  static const double artboardWidth = 1536;
  static const double artboardHeight = 1536;
  static const int rowCount = 15;
  static const int columnCount = 11;
  static const int cellCount = (rowCount - 1) * (columnCount - 1);

  // Hidden continuations under the upper roller and lower printer body.
  // They do not alter the measured 15 x 11 reference grid.
  static const double topCapY = 155.0;
  static const double bottomCapY = 1536.0;
  static const int surfaceRowCount = rowCount + 2;
  static const int surfaceCellCount = (surfaceRowCount - 1) * (columnCount - 1);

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

  // The first and last rows continue the same sheet under the fixed housings.
  static const List<double> surfaceRowY = [topCapY, ...rowY, bottomCapY];

  static final List<List<double>> surfaceRowX =
      List<List<double>>.unmodifiable([
        List<double>.unmodifiable([
          for (var column = 0; column < columnCount; column++)
            rowX[0][column] +
                (rowX[0][column] - rowX[1][column]) *
                    (rowY[0] - topCapY) /
                    (rowY[1] - rowY[0]),
        ]),
        ...rowX,
        List<double>.unmodifiable([
          for (var column = 0; column < columnCount; column++)
            rowX[rowCount - 1][column] +
                (rowX[rowCount - 1][column] -
                        rowX[rowCount - 2][column]) *
                    (bottomCapY - rowY[rowCount - 1]) /
                    (rowY[rowCount - 1] - rowY[rowCount - 2]),
        ]),
      ]);

  static final List<ui.Offset> surfacePoints = List<ui.Offset>.unmodifiable([
    for (var row = 0; row < surfaceRowCount; row++)
      for (var column = 0; column < columnCount; column++)
        ui.Offset(surfaceRowX[row][column], surfaceRowY[row]),
  ]);

  // Hidden rows sample the nearest measured material edge to avoid texture gaps.
  static final List<ui.Offset> surfaceTexturePoints =
      List<ui.Offset>.unmodifiable([
        for (var row = 0; row < surfaceRowCount; row++)
          for (var column = 0; column < columnCount; column++)
            ui.Offset(
              surfaceRowX[row][column],
              row == 0
                  ? rowY.first
                  : row == surfaceRowCount - 1
                  ? rowY.last
                  : rowY[row - 1],
            ),
      ]);

  static final List<int> surfaceTriangleIndices = () {
    final result = <int>[];
    for (var row = 0; row < surfaceRowCount - 1; row++) {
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

  /// Generates the 2D triangle mesh. The image texture coordinates stay
  /// attached to the paper while the screen positions move during feed.
  /// Positive Y carries the connected sheet through the curl/underside.
  static List<ui.Offset> buildScreenPositions({double feedOffsetY = 0}) {
    if (!feedOffsetY.isFinite) {
      throw ArgumentError.value(feedOffsetY, 'feedOffsetY');
    }
    return [
      for (final point in surfacePoints)
        ui.Offset(point.dx, point.dy + feedOffsetY),
    ];
  }

  static ui.Vertices buildVertices({double feedOffsetY = 0}) {
    return ui.Vertices(
      ui.VertexMode.triangles,
      buildScreenPositions(feedOffsetY: feedOffsetY),
      textureCoordinates: surfaceTexturePoints,
      indices: surfaceTriangleIndices,
    );
  }

  /// Closed surface silhouette includes hidden continuations under both housings.
  static ui.Path get boundaryPath {
    final lastRow = surfaceRowCount - 1;
    final path = ui.Path()
      ..moveTo(surfaceRowX[0][0], surfaceRowY[0]);
    for (var row = 1; row < surfaceRowCount; row++) {
      path.lineTo(surfaceRowX[row][0], surfaceRowY[row]);
    }
    for (var column = 1; column < columnCount; column++) {
      path.lineTo(surfaceRowX[lastRow][column], surfaceRowY[lastRow]);
    }
    for (var row = lastRow - 1; row >= 0; row--) {
      path.lineTo(surfaceRowX[row][columnCount - 1], surfaceRowY[row]);
    }
    return path..close();
  }

  /// Exports the measured grid over the approved static background for review.
  static void paintDiagnosticGrid(
    ui.Canvas canvas, {
    double feedOffsetY = 0,
  }) {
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

    for (var row = 0; row < surfaceRowCount; row++) {
      final y = surfaceRowY[row] + feedOffsetY;
      final path = ui.Path()..moveTo(surfaceRowX[row][0], y);
      for (var column = 1; column < columnCount; column++) {
        path.lineTo(surfaceRowX[row][column], y);
      }
      canvas.drawPath(path, horizontal);
    }
    for (var column = 0; column < columnCount; column++) {
      final path = ui.Path()
        ..moveTo(surfaceRowX[0][column], surfaceRowY[0] + feedOffsetY);
      for (var row = 1; row < surfaceRowCount; row++) {
        path.lineTo(
          surfaceRowX[row][column],
          surfaceRowY[row] + feedOffsetY,
        );
      }
      canvas.drawPath(path, vertical);
    }
  }
}
