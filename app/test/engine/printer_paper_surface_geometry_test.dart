import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';

void main() {
  test('paper geometry uses the calibrated ten-by-fourteen control grid', () {
    expect(PrinterPaperSurface.gridColumnCount, 10);
    expect(PrinterPaperSurface.gridRowCount, 14);

    final rows = PrinterPaperSurface.gridRowYValues;
    expect(rows, hasLength(15));
    expect(rows.first, closeTo(PrinterPaperSurface.topY, 0.001));
    expect(rows[10], closeTo(PrinterPaperSurface.curlStartY, 0.001));
    expect(rows.last, closeTo(PrinterPaperSurface.bottomY, 0.001));

    for (var index = 1; index < rows.length; index++) {
      expect(rows[index], greaterThan(rows[index - 1]));
    }

    expect(
      rows[2] - rows[1],
      greaterThan(rows[1] - rows[0]),
      reason: 'The projected flat-sheet cells expand toward the viewer.',
    );
    expect(
      rows[13] - rows[12],
      lessThan(rows[12] - rows[11]),
      reason: 'The projected curl cells progressively compress.',
    );
    expect(
      rows[14] - rows[13],
      lessThan(rows[13] - rows[12]),
      reason: 'The final curl cell is the most foreshortened.',
    );
    expect(
      PrinterPaperSurface.calibrationGridPath.computeMetrics(),
      isNotEmpty,
    );
  });

  test('paper material coordinates are unchanged before feed', () {
    final samples = <double>[
      PrinterPaperSurface.topY,
      ...PrinterPaperSurface.gridRowYValues,
      420,
      760,
      1100,
      1300,
      PrinterPaperSurface.bottomY,
    ];
    for (final y in samples) {
      expect(PrinterPaperSurface.mapMaterialY(y, 0), closeTo(y, 0.001));
    }
  });

  test(
    'surface feed distance brings the selected card top to the curl edge',
    () {
      const cardTop = 640.0;
      const curlFaceTop = 1300.0;
      final feedDistance = PrinterPaperSurface.surfaceDistanceBetween(
        cardTop,
        curlFaceTop,
      );
      expect(
        PrinterPaperSurface.mapMaterialY(cardTop, feedDistance),
        closeTo(curlFaceTop, 0.01),
      );
    },
  );

  test('curl foreshortening comes from calibrated grid spacing', () {
    final flatScale = PrinterPaperSurface.longitudinalScaleAt(1100);
    final curlScale = PrinterPaperSurface.longitudinalScaleAt(1400);
    expect(curlScale, lessThan(flatScale));
    expect(curlScale, greaterThan(0));
    expect(
      PrinterPaperSurface.verticalScaleBetween(1180, 1400),
      lessThan(PrinterPaperSurface.horizontalScaleBetween(1180, 1400)),
    );
  });

  test(
    'paper material mapping stays monotonic through the full feed range',
    () {
      final feedDistance = PrinterPaperSurface.surfaceDistanceBetween(
        640,
        1300,
      );
      var previous = PrinterPaperSurface.mapMaterialY(
        PrinterPaperSurface.topY,
        feedDistance,
      );
      final visibleSourceBottom = PrinterPaperSurface.sourceYAtVisibleBottom(
        feedDistance,
      );
      for (var y = 255.0; y <= visibleSourceBottom; y += 5) {
        final current = PrinterPaperSurface.mapMaterialY(y, feedDistance);
        expect(current, greaterThan(previous));
        expect(current, lessThanOrEqualTo(PrinterPaperSurface.bottomY));
        previous = current;
      }
    },
  );

  test(
    'incoming blank strip and outgoing sheet share the exact material join',
    () {
      final feedDistance = PrinterPaperSurface.surfaceDistanceBetween(
        640,
        1300,
      );
      final topY = PrinterPaperSurface.topY;
      final joinY = PrinterPaperSurface.mapMaterialY(topY, feedDistance);

      expect(
        PrinterPaperSurface.incomingSourceYAtTarget(joinY, feedDistance),
        closeTo(topY, 0.001),
      );
      expect(
        PrinterPaperSurface.incomingSourceYAtTarget(topY, feedDistance),
        closeTo(joinY, 0.001),
      );

      var previousSourceY = double.infinity;
      for (var step = 0; step <= 12; step++) {
        final t = step / 12;
        final targetCoordinate =
            PrinterPaperSurface.surfaceCoordinateAt(topY) +
            feedDistance * t;
        final targetY = PrinterPaperSurface.screenYAtSurfaceCoordinate(
          targetCoordinate,
        );
        final sourceY = PrinterPaperSurface.incomingSourceYAtTarget(
          targetY,
          feedDistance,
        );
        expect(sourceY, lessThanOrEqualTo(previousSourceY));
        previousSourceY = sourceY;
      }
    },
  );
}
