import 'dart:math';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:test/test.dart';

class _FixedRandom implements Random {
  _FixedRandom(this.value);

  final int value;
  int nextIntCalls = 0;

  @override
  int nextInt(int max) {
    nextIntCalls++;
    return value % max;
  }

  @override
  bool nextBool() => value.isOdd;

  @override
  double nextDouble() => (value % 10) / 10;
}

void main() {
  test('three cards print immediately and leave the fourth slot open', () {
    final segmenter = FreeSmallSheetSegmenter(random: _FixedRandom(0));

    final placements = [
      for (var index = 1; index <= 3; index++)
        segmenter.placeCard(
          requestId: 'free-$index',
          kind: PrintSheetRequestKind.free,
          availableFreeSmallCards: index == 1 ? 4 : null,
        ),
    ];

    expect(placements.map((item) => item.slotIndex), [1, 2, 3]);
    expect(placements.every((item) => !item.rollAfter), isTrue);
    expect(placements.map((item) => item.templateId).toSet(), {'T1'});
    expect(segmenter.openSheet?.capacity, 4);
    expect(segmenter.openSheet?.usedSlots, 3);
    expect(segmenter.openSheet?.remainingSlots, 1);
  });

  test('the fourth request fills the open sheet and the fifth starts next', () {
    final segmenter = FreeSmallSheetSegmenter(random: _FixedRandom(0));

    for (var index = 1; index <= 3; index++) {
      segmenter.placeCard(
        requestId: 'card-$index',
        kind: PrintSheetRequestKind.free,
        availableFreeSmallCards: index == 1 ? 4 : null,
      );
    }

    final fourth = segmenter.placeCard(
      requestId: 'card-4',
      kind: PrintSheetRequestKind.smallGift,
    );
    final fifth = segmenter.placeCard(
      requestId: 'card-5',
      kind: PrintSheetRequestKind.free,
      availableFreeSmallCards: 1,
    );

    expect(fourth.slotIndex, 4);
    expect(fourth.rollAfter, isTrue);
    expect(segmenter.openSheet?.usedSlots, 1);
    expect(fifth.sheetNumber, isNot(fourth.sheetNumber));
    expect(fifth.slotIndex, 1);
    expect(fifth.capacity, 4);
  });

  test('available batch size selects the 4, 5, or 6 card capacity', () {
    for (final available in [1, 2, 3, 4]) {
      expect(
        FreeSmallSheetTemplate.capacityForAvailableCards(available),
        4,
      );
    }
    expect(FreeSmallSheetTemplate.capacityForAvailableCards(5), 5);
    for (final available in [6, 7, 10, 1000]) {
      expect(
        FreeSmallSheetTemplate.capacityForAvailableCards(available),
        6,
      );
    }
  });

  test('each capacity selects both approved variants with equal random range',
      () {
    const expected = {
      4: ['T1', 'T2'],
      5: ['T3', 'T4'],
      6: ['T5', 'T6'],
    };

    for (final capacity in [4, 5, 6]) {
      final first = FreeSmallSheetTemplate.chooseForAvailableCards(
        availableFreeSmallCards: capacity,
        random: _FixedRandom(0),
      );
      final second = FreeSmallSheetTemplate.chooseForAvailableCards(
        availableFreeSmallCards: capacity,
        random: _FixedRandom(1),
      );
      expect(
        [first.templateId, second.templateId],
        expected[capacity],
      );
      expect(first.capacity, capacity);
      expect(second.capacity, capacity);
    }
  });

  test('an open sheet keeps its original template when the queue count changes',
      () {
    final random = _FixedRandom(1);
    final segmenter = FreeSmallSheetSegmenter(random: random);

    final first = segmenter.placeCard(
      requestId: 'free-1',
      kind: PrintSheetRequestKind.free,
      availableFreeSmallCards: 5,
    );
    final second = segmenter.placeCard(
      requestId: 'small-1',
      kind: PrintSheetRequestKind.smallGift,
      availableFreeSmallCards: 20,
    );

    expect(first.templateId, 'T4');
    expect(first.capacity, 5);
    expect(second.templateId, 'T4');
    expect(second.capacity, 5);
    expect(second.sheetNumber, first.sheetNumber);
    expect(random.nextIntCalls, 1);

    segmenter.placeCard(
      requestId: 'free-3',
      kind: PrintSheetRequestKind.free,
    );
    segmenter.placeCard(
      requestId: 'free-4',
      kind: PrintSheetRequestKind.free,
    );
    final fifth = segmenter.placeCard(
      requestId: 'free-5',
      kind: PrintSheetRequestKind.free,
    );
    expect(fifth.rollAfter, isTrue);

    final nextSheet = segmenter.placeCard(
      requestId: 'free-6',
      kind: PrintSheetRequestKind.free,
      availableFreeSmallCards: 6,
    );
    expect(nextSheet.templateId, 'T6');
    expect(nextSheet.capacity, 6);
    expect(random.nextIntCalls, 2);
  });

  test('Large+ rolls an incomplete Free/Small sheet and prints alone', () {
    final segmenter = FreeSmallSheetSegmenter(random: _FixedRandom(0));
    final first = segmenter.placeCard(
      requestId: 'free-1',
      kind: PrintSheetRequestKind.free,
      availableFreeSmallCards: 4,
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
      availableFreeSmallCards: 4,
    );
    expect(nextFree.sheetNumber, isNot(large.sheetNumber));
    expect(nextFree.templateId, 'T1');
  });

  test('LIVE end rolls an incomplete sheet', () {
    final segmenter = FreeSmallSheetSegmenter(random: _FixedRandom(0));
    segmenter.placeCard(
      requestId: 'free-1',
      kind: PrintSheetRequestKind.free,
      availableFreeSmallCards: 5,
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

  test('opening a sheet requires a positive available-card count', () {
    final segmenter = FreeSmallSheetSegmenter(random: _FixedRandom(0));

    expect(
      () => segmenter.placeCard(
        requestId: 'missing-count',
        kind: PrintSheetRequestKind.free,
      ),
      throwsArgumentError,
    );
    expect(
      () => segmenter.placeCard(
        requestId: 'zero-count',
        kind: PrintSheetRequestKind.free,
        availableFreeSmallCards: 0,
      ),
      throwsArgumentError,
    );
    expect(segmenter.openSheet, isNull);
  });
}
