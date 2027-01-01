import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';

void main() {
  test('standby crossbar ends align with slider bore centres', () {
    final left = PrinterStageGeometry.standbyLeftBore;
    final right = PrinterStageGeometry.standbyRightBore;

    expect(
      (left.dx - PrinterStageGeometry.crossbarRect.left).abs(),
      lessThan(1),
    );
    expect(
      (right.dx - PrinterStageGeometry.crossbarRect.right).abs(),
      lessThan(1),
    );
    expect(
      (left.dy - PrinterStageGeometry.crossbarRect.center.dy).abs(),
      lessThan(1),
    );
    expect(
      (right.dy - PrinterStageGeometry.crossbarRect.center.dy).abs(),
      lessThan(1),
    );
  });

  test('standby printhead ears align to crossbar and lamp remains off', () {
    final barY = PrinterStageGeometry.crossbarRect.center.dy;

    expect(
      (PrinterStageGeometry.standbyPrintHeadLeftEar.dy - barY).abs(),
      lessThan(1),
    );
    expect(
      (PrinterStageGeometry.standbyPrintHeadRightEar.dy - barY).abs(),
      lessThan(1),
    );
    expect(PrinterStageGeometry.standbyLampEnabled, isFalse);
  });

  test('standby nozzle anchor matches the official printhead opening', () {
    final nozzle = PrinterStageGeometry.standbyNozzle;

    expect(nozzle.dx, closeTo(767.8, 0.5));
    expect(nozzle.dy, closeTo(298.7, 0.5));
  });
}
