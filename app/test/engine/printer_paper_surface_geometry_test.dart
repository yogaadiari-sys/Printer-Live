import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';

void main() {
  test('paper material coordinates are unchanged before feed', () {
    for (final y in <double>[250, 420, 760, 1100, 1300, 1436]) {
      expect(PrinterPaperSurface.mapMaterialY(y, 0), closeTo(y, 0.001));
    }
  });

  test(
    'surface feed distance brings the selected card top to the curl edge',
    () {
      const cardTop = 640.0;
      final feedDistance = PrinterPaperSurface.surfaceDistanceBetween(
        cardTop,
        1300,
      );
      expect(
        PrinterPaperSurface.mapMaterialY(cardTop, feedDistance),
        closeTo(1300, 0.01),
      );
    },
  );

  test(
    'flat-sheet perspective scales vertical and horizontal axes together',
    () {
      const sourceY = 460.0;
      const targetY = 960.0;
      final horizontal = PrinterPaperSurface.horizontalScaleBetween(
        sourceY,
        targetY,
      );
      final vertical = PrinterPaperSurface.verticalScaleBetween(
        sourceY,
        targetY,
      );
      expect(vertical, closeTo(horizontal, 0.001));
    },
  );

  test('curl face applies controlled longitudinal foreshortening', () {
    const sourceY = 1180.0;
    const targetY = 1400.0;
    final horizontal = PrinterPaperSurface.horizontalScaleBetween(
      sourceY,
      targetY,
    );
    final vertical = PrinterPaperSurface.verticalScaleBetween(sourceY, targetY);
    expect(vertical, lessThan(horizontal));
    expect(vertical, greaterThan(0.1));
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
}
