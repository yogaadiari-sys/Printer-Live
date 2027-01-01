import 'dart:ui' as ui;

/// A measured cross-section of the approved paper surface on the 1536 px
/// printer artboard. The coordinates come from the supplied paper-grid map.
class PrinterPaperSurfaceStation {
  const PrinterPaperSurfaceStation({
    required this.y,
    required this.leftX,
    required this.rightX,
  });

  final double y;
  final double leftX;
  final double rightX;
}

/// Coordinates of one point attached to the paper, independent of its current
/// screen position. Artwork and paper use this same material coordinate.
class PrinterPaperMaterialPoint {
  const PrinterPaperMaterialPoint({
    required this.u,
    required this.y,
  });

  /// Horizontal material coordinate: 0 is the left edge, 1 is the right edge.
  final double u;

  /// Longitudinal material coordinate in artboard pixels.
  final double y;
}

enum PrinterPaperSurfaceZone {
  flat,
  transition,
  curlFace,
}

/// Calibrated 2D surface envelope for the user's 1536 x 1536 paper map.
///
/// The flat-sheet stations and curl-zone boundaries are measured from the
/// supplied guide image. The transition and curl-face stations only describe
/// the visible envelope; they do not claim to be a 3D radius or a physical
/// paper-thickness model.
class PrinterPaperSurfaceGeometry {
  PrinterPaperSurfaceGeometry._();

  static const double artboardWidth = 1536;
  static const double artboardHeight = 1536;

  static const double flatTopY = 220;
  static const double flatBottomY = 1220;
  static const double curlFaceTopY = 1300;
  static const double curlFaceBottomY = 1436;

  /// Measured horizontal cross-sections from the paper-grid reference.
  ///
  /// Rows 220, 500, 700, 900 and 1100 trace the flat sheet. Y=1220 marks the
  /// top of the estimated curl transition. Y=1300 and 1436 bound the visible
  /// curl face.
  static const List<PrinterPaperSurfaceStation> stations = [
    PrinterPaperSurfaceStation(y: 220, leftX: 290, rightX: 1246),
    PrinterPaperSurfaceStation(y: 500, leftX: 221, rightX: 1314),
    PrinterPaperSurfaceStation(y: 700, leftX: 176, rightX: 1359),
    PrinterPaperSurfaceStation(y: 900, leftX: 131, rightX: 1404),
    PrinterPaperSurfaceStation(y: 1100, leftX: 86, rightX: 1449),
    PrinterPaperSurfaceStation(y: 1220, leftX: 64, rightX: 1471),
    PrinterPaperSurfaceStation(y: 1300, leftX: 45, rightX: 1489),
    PrinterPaperSurfaceStation(y: 1436, leftX: 70, rightX: 1463),
  ];

  static const int flatStationCount = 6;

  static PrinterPaperSurfaceZone zoneAt(double y) {
    _checkY(y);
    if (y < flatBottomY) return PrinterPaperSurfaceZone.flat;
    if (y < curlFaceTopY) return PrinterPaperSurfaceZone.transition;
    return PrinterPaperSurfaceZone.curlFace;
  }

  static double leftEdgeAt(double y) => _edgeAt(y, useRightEdge: false);

  static double rightEdgeAt(double y) => _edgeAt(y, useRightEdge: true);

  static double widthAt(double y) => rightEdgeAt(y) - leftEdgeAt(y);

  /// Maps normalized horizontal position and a surface Y coordinate to the
  /// measured paper envelope. Interpolation is confined to adjacent measured
  /// stations, so all control rows remain exact.
  static ui.Offset pointAt({
    required double u,
    required double y,
  }) {
    if (!u.isFinite || u < 0 || u > 1) {
      throw RangeError.range(u, 0, 1, 'u');
    }
    final left = leftEdgeAt(y);
    final right = rightEdgeAt(y);
    return ui.Offset(left + (right - left) * u, y);
  }

  /// Converts a point on the paper to a stable material coordinate.
  ///
  /// A point outside the measured paper envelope is rejected rather than
  /// silently clamped, because clamping would distort artwork at the edges.
  static PrinterPaperMaterialPoint materialCoordinatesOf(
    ui.Offset screenPoint,
  ) {
    final left = leftEdgeAt(screenPoint.dy);
    final right = rightEdgeAt(screenPoint.dy);
    if (screenPoint.dx < left || screenPoint.dx > right) {
      throw RangeError(
        'Point $screenPoint is outside the measured paper envelope.',
      );
    }
    return PrinterPaperMaterialPoint(
      u: (screenPoint.dx - left) / (right - left),
      y: screenPoint.dy,
    );
  }

  /// Places a paper-attached point after a feed displacement.
  ///
  /// The caller supplies the same [PrinterPaperMaterialPoint] for the paper
  /// and its artwork. This keeps both attached to one surface mapping.
  static ui.Offset mapMaterialPoint(
    PrinterPaperMaterialPoint materialPoint, {
    required double feedDistance,
  }) {
    if (!feedDistance.isFinite) {
      throw ArgumentError.value(feedDistance, 'feedDistance');
    }
    return pointAt(
      u: materialPoint.u,
      y: materialPoint.y + feedDistance,
    );
  }

  /// Builds row-major control vertices for the measured surface stations.
  ///
  /// [columns] is an interpolation resolution, not a new measured dimension.
  /// The measured station rows are always retained exactly.
  static List<ui.Offset> buildStationGrid({required int columns}) {
    if (columns < 1 || columns > 64) {
      throw RangeError.range(columns, 1, 64, 'columns');
    }
    return List<ui.Offset>.unmodifiable([
      for (final station in stations)
        for (var column = 0; column <= columns; column++)
          pointAt(
            u: column / columns,
            y: station.y,
          ),
    ]);
  }

  /// Draws the supplied measured control rows and zone boundaries over the
  /// official static background for PNG review.
  static void paintDiagnosticOverlay(ui.Canvas canvas) {
    final flatPaint = ui.Paint()
      ..color = const ui.Color(0xFF20B5F3)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 3
      ..isAntiAlias = true;

    final topPaint = ui.Paint()
      ..color = const ui.Color(0xFFFFD638)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 4
      ..isAntiAlias = true;

    final curlPaint = ui.Paint()
      ..color = const ui.Color(0xFFFFA52C)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 4
      ..isAntiAlias = true;

    final markerPaint = ui.Paint()
      ..color = const ui.Color(0xFF20B5F3)
      ..style = ui.PaintingStyle.fill
      ..isAntiAlias = true;

    final flatLeft = ui.Path()
      ..moveTo(stations.first.leftX, stations.first.y);
    final flatRight = ui.Path()
      ..moveTo(stations.first.rightX, stations.first.y);
    for (var index = 1; index < flatStationCount; index++) {
      final station = stations[index];
      flatLeft.lineTo(station.leftX, station.y);
      flatRight.lineTo(station.rightX, station.y);
    }
    canvas
      ..drawPath(flatLeft, flatPaint)
      ..drawPath(flatRight, flatPaint);

    final top = stations.first;
    canvas.drawLine(
      ui.Offset(top.leftX, top.y),
      ui.Offset(top.rightX, top.y),
      topPaint,
    );

    for (var index = 1; index < flatStationCount - 1; index++) {
      final station = stations[index];
      canvas.drawLine(
        ui.Offset(station.leftX, station.y),
        ui.Offset(station.rightX, station.y),
        flatPaint,
      );
      canvas
        ..drawCircle(
          ui.Offset(station.leftX, station.y),
          5,
          markerPaint,
        )
        ..drawCircle(
          ui.Offset(station.rightX, station.y),
          5,
          markerPaint,
        );
    }

    final flatBottom = stations[flatStationCount - 1];
    canvas.drawLine(
      ui.Offset(flatBottom.leftX, flatBottom.y),
      ui.Offset(flatBottom.rightX, flatBottom.y),
      topPaint,
    );

    final curlLeft = ui.Path()
      ..moveTo(flatBottom.leftX, flatBottom.y);
    final curlRight = ui.Path()
      ..moveTo(flatBottom.rightX, flatBottom.y);
    for (var index = flatStationCount; index < stations.length; index++) {
      final station = stations[index];
      curlLeft.lineTo(station.leftX, station.y);
      curlRight.lineTo(station.rightX, station.y);
    }
    canvas
      ..drawPath(curlLeft, curlPaint)
      ..drawPath(curlRight, curlPaint);

    for (final index in [flatStationCount, flatStationCount + 1]) {
      final station = stations[index];
      canvas.drawLine(
        ui.Offset(station.leftX, station.y),
        ui.Offset(station.rightX, station.y),
        curlPaint,
      );
    }

    final curlBottom = stations.last;
    canvas.drawLine(
      ui.Offset(curlBottom.leftX, curlBottom.y),
      ui.Offset(curlBottom.rightX, curlBottom.y),
      curlPaint,
    );
  }

  static double _edgeAt(double y, {required bool useRightEdge}) {
    _checkY(y);
    for (var index = 0; index < stations.length - 1; index++) {
      final start = stations[index];
      final end = stations[index + 1];
      if (y <= end.y) {
        final startX = useRightEdge ? start.rightX : start.leftX;
        final endX = useRightEdge ? end.rightX : end.leftX;
        final progress = (y - start.y) / (end.y - start.y);
        return startX + (endX - startX) * progress;
      }
    }
    return useRightEdge ? stations.last.rightX : stations.last.leftX;
  }

  static void _checkY(double y) {
    if (!y.isFinite ||
        y < stations.first.y ||
        y > stations.last.y) {
      throw RangeError.range(
        y,
        stations.first.y,
        stations.last.y,
        'y',
      );
    }
  }
}
