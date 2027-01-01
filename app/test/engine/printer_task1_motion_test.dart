import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/print_timeline.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/printer_task1_motion.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'moving crossbar centreline passes through both printhead mounting ears',
    () {
      final nozzles = <ui.Offset>[
        PrinterStageGeometry.standbyNozzle,
        const ui.Offset(560, 520),
        const ui.Offset(920, 760),
      ];
      for (final nozzle in nozzles) {
        final geometry = PrinterTask1MechanismGeometry.forNozzle(nozzle);
        final crossbarY = geometry.crossbarRect.center.dy;

        expect(crossbarY, closeTo(geometry.leftPrintHeadEar.dy, 0.001));
        expect(crossbarY, closeTo(geometry.rightPrintHeadEar.dy, 0.001));
        expect(
          geometry.leftPrintHeadEar.dx,
          greaterThan(geometry.crossbarRect.left),
        );
        expect(
          geometry.rightPrintHeadEar.dx,
          lessThan(geometry.crossbarRect.right),
        );
        expect(
          geometry.crossbarRect.left,
          closeTo(geometry.leftSliderBoreCenter.dx, 0.001),
        );
        expect(
          geometry.crossbarRect.right,
          closeTo(geometry.rightSliderBoreCenter.dx, 0.001),
        );
      }
    },
  );

  test(
    'Task 1 maps the five active photo sweeps to alternating directions',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final plan = PrinterTask1MotionPlan.fromAssets(
        archive: archive,
        sheetTemplateId: 'T1',
        cardTemplatesByPhysicalSlot: const [
          '01_free_classic',
          '02_small_rose',
          '03_small_ribbon',
          '01_free_classic',
        ],
        orderedSlots: const [3, 2, 1, 4],
      );

      expect(plan.orderedSlots, const [3, 2, 1, 4]);
      final geometry = plan.cardsBySlot[3]!;
      for (var pass = 0; pass < 5; pass++) {
        final start = geometry.photoPoint(pass, 0);
        final end = geometry.photoPoint(pass, 1);
        if (pass.isEven) {
          expect(start.dx, lessThan(end.dx));
        } else {
          expect(start.dx, greaterThan(end.dx));
        }
      }

      final firstProfile = plan.profileFor(orderIndex: 0, isFinalCard: false);
      final sweeps = firstProfile.segments
          .where((segment) => segment.phase == PrinterMotionPhase.photoSweep)
          .toList(growable: false);
      expect(sweeps, hasLength(5));
      expect(sweeps.map((segment) => segment.passIndex).toList(), const [
        0,
        1,
        2,
        3,
        4,
      ]);
      expect(
        firstProfile.segments.any(
          (segment) =>
              segment.phase == PrinterMotionPhase.returnToStandby ||
              segment.phase == PrinterMotionPhase.paperFeed,
        ),
        isFalse,
      );
    },
  );

  test(
    'Task 1 closes the sheet with return first and one paper feed',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final plan = PrinterTask1MotionPlan.fromAssets(
        archive: archive,
        sheetTemplateId: 'T5',
        cardTemplatesByPhysicalSlot: const [
          '01_free_classic',
          '02_small_rose',
          '03_small_ribbon',
          '01_free_classic',
          '02_small_rose',
          '03_small_ribbon',
        ],
        orderedSlots: const [5, 2, 6, 1, 4, 3],
      );

      final finalProfile = plan.profileFor(orderIndex: 5, isFinalCard: true);
      expect(
        finalProfile.segments
            .where((segment) => segment.phase == PrinterMotionPhase.photoSweep)
            .length,
        5,
      );
      expect(
        finalProfile.segments
            .where(
              (segment) => segment.phase == PrinterMotionPhase.returnToStandby,
            )
            .length,
        1,
      );
      expect(
        finalProfile.segments
            .where((segment) => segment.phase == PrinterMotionPhase.paperFeed)
            .length,
        1,
      );
      expect(
        finalProfile.segments
            .map((segment) => segment.phase)
            .toList()
            .sublist(finalProfile.segments.length - 2),
        const [
          PrinterMotionPhase.returnToStandby,
          PrinterMotionPhase.paperFeed,
        ],
      );
      expect(
        PrintTimeline(finalProfile)
            .frameAt(finalProfile.totalDuration)
            .completed,
        isTrue,
      );
    },
  );

  test(
    'all six approved sheet patterns accept exactly their physical slots',
    () async {
      final archive = await RuntimeAssetArchive.load();
      const capacities = <String, int>{
        'T1': 4,
        'T2': 4,
        'T3': 5,
        'T4': 5,
        'T5': 6,
        'T6': 6,
      };
      for (final entry in capacities.entries) {
        final slots = List<int>.generate(entry.value, (index) => index + 1);
        final plan = PrinterTask1MotionPlan.fromAssets(
          archive: archive,
          sheetTemplateId: entry.key,
          cardTemplatesByPhysicalSlot: List<String>.generate(
            entry.value,
            (index) => index.isEven ? '01_free_classic' : '02_small_rose',
          ),
          orderedSlots: slots.reversed.toList(growable: false),
        );
        expect(plan.cardsBySlot.keys.toSet(), slots.toSet());
        expect(plan.orderedSlots, slots.reversed.toList(growable: false));
      }
    },
  );

  test('Task 1 rejects duplicate or missing physical slots', () async {
    final archive = await RuntimeAssetArchive.load();
    expect(
      () => PrinterTask1MotionPlan.fromAssets(
        archive: archive,
        sheetTemplateId: 'T1',
        cardTemplatesByPhysicalSlot: const [
          '01_free_classic',
          '02_small_rose',
          '03_small_ribbon',
          '01_free_classic',
        ],
        orderedSlots: const [1, 2, 2, 4],
      ),
      throwsArgumentError,
    );
  });
}
