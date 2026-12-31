import 'package:pfp_printer/pfp_printer.dart';
import 'package:test/test.dart';

void main() {
  test('three cards print immediately and leave the fourth slot open', () {
    final segmenter = FreeSmallSheetSegmenter(
      chooseTemplate: () => FreeSmallSheetTemplate.approved[0],
    );

    final placements = [
      for (var index = 1; index <= 3; index++)
        segmenter.placeCard(
          requestId: 'free-$index',
          kind: PrintSheetRequestKind.free,
        ),
    ];

    expect(placements.map((item) => item.slotIndex), [1, 2, 3]);
    expect(placements.every((item) => !item.rollAfter), isTrue);
    expect(segmenter.openSheet?.usedSlots, 3);
    expect(segmenter.openSheet?.remainingSlots, 1);
  });

  test('the fourth request fills the open sheet and the fifth starts next',
      () {
    final segmenter = FreeSmallSheetSegmenter(
      chooseTemplate: () => FreeSmallSheetTemplate.approved[0],
    );

    for (var index = 1; index <= 3; index++) {
      segmenter.placeCard(
        requestId: 'card-$index',
        kind: PrintSheetRequestKind.free,
      );
    }

    final fourth = segmenter.placeCard(
      requestId: 'card-4',
      kind: PrintSheetRequestKind.smallGift,
    );
    final fifth = segmenter.placeCard(
      requestId: 'card-5',
      kind: PrintSheetRequestKind.free,
    );

    expect(fourth.slotIndex, 4);
    expect(fourth.rollAfter, isTrue);
    expect(segmenter.openSheet?.usedSlots, 1);
    expect(fifth.sheetNumber, isNot(fourth.sheetNumber));
    expect(fifth.slotIndex, 1);
  });

  test('the same fill rule works for five- and six-card layouts', () {
    for (final template in FreeSmallSheetTemplate.approved.skip(2)) {
      final segmenter = FreeSmallSheetSegmenter(
        chooseTemplate: () => template,
      );

      for (var index = 1; index < template.capacity; index++) {
        final placement = segmenter.placeCard(
          requestId: 'before-$index',
          kind: PrintSheetRequestKind.free,
        );
        expect(placement.rollAfter, isFalse);
      }
      final finalCard = segmenter.placeCard(
        requestId: 'last',
        kind: PrintSheetRequestKind.smallGift,
      );
      expect(finalCard.slotIndex, template.capacity);
      expect(finalCard.rollAfter, isTrue);
      expect(segmenter.openSheet, isNull);
    }
  });

  test('Large+ rolls an incomplete Free/Small sheet and prints alone', () {
    final segmenter = FreeSmallSheetSegmenter(
      chooseTemplate: () => FreeSmallSheetTemplate.approved[0],
    );
    final first = segmenter.placeCard(
      requestId: 'free-1',
      kind: PrintSheetRequestKind.free,
    );
    final second = segmenter.placeCard(
      requestId: 'small-1',
      kind: PrintSheetRequestKind.smallGift,
    );

    final large = segmenter.placeCard(
      requestId: 'large-1',
      kind: PrintSheetRequestKind.largeGift,
    );

    expect(first.templateId, 'T1');
    expect(second.sheetNumber, first.sheetNumber);
    expect(large.rollBefore, isTrue);
    expect(large.rolledSheetNumber, first.sheetNumber);
    expect(large.isStandalone, isTrue);
    expect(large.capacity, 1);
    expect(large.slotIndex, 1);
    expect(large.rollAfter, isTrue);
    expect(segmenter.openSheet, isNull);

    final nextFree = segmenter.placeCard(
      requestId: 'free-2',
      kind: PrintSheetRequestKind.free,
    );
    expect(nextFree.sheetNumber, isNot(large.sheetNumber));
    expect(nextFree.templateId, 'T1');
  });

  test('LIVE end rolls an incomplete sheet', () {
    final segmenter = FreeSmallSheetSegmenter(
      chooseTemplate: () => FreeSmallSheetTemplate.approved[2],
    );
    segmenter.placeCard(
      requestId: 'free-1',
      kind: PrintSheetRequestKind.free,
    );
    segmenter.placeCard(
      requestId: 'small-1',
      kind: PrintSheetRequestKind.smallGift,
    );

    final roll = segmenter.endLive();
    expect(roll, isNotNull);
    expect(roll!.templateId, 'T3');
    expect(roll.usedSlots, 2);
    expect(roll.capacity, 5);
    expect(segmenter.openSheet, isNull);
    expect(segmenter.endLive(), isNull);
  });

  test('only the six approved T1-T6 layout capacities can be selected', () {
    final segmenter = FreeSmallSheetSegmenter(
      chooseTemplate: () => const FreeSmallSheetTemplate(
        templateId: 'T7',
        capacity: 4,
      ),
    );

    expect(
      () => segmenter.placeCard(
        requestId: 'free-1',
        kind: PrintSheetRequestKind.free,
      ),
      throwsArgumentError,
    );
  });
}
