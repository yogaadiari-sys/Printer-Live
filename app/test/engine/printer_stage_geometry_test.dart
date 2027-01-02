import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';

void main() {
  test('v2 standby mechanism anchors align to crossbar', () {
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
    expect(PrinterStageGeometry.standbyLampEnabled, isFalse);
  });
}
