import 'dart:math';

enum PrintSheetRequestKind {
  free,
  smallGift,
  largeGift,
  veryLargeGift,
  superGift,
}

class FreeSmallSheetTemplate {
  const FreeSmallSheetTemplate({
    required this.templateId,
    required this.capacity,
  });

  final String templateId;
  final int capacity;

  static const approved = <FreeSmallSheetTemplate>[
    FreeSmallSheetTemplate(templateId: 'T1', capacity: 4),
    FreeSmallSheetTemplate(templateId: 'T2', capacity: 4),
    FreeSmallSheetTemplate(templateId: 'T3', capacity: 5),
    FreeSmallSheetTemplate(templateId: 'T4', capacity: 5),
    FreeSmallSheetTemplate(templateId: 'T5', capacity: 6),
    FreeSmallSheetTemplate(templateId: 'T6', capacity: 6),
  ];

  /// Chooses the smallest approved sheet that can hold the Free/Small jobs
  /// already available when a new sheet opens. The current request is
  /// included in [availableFreeSmallCards].
  static int capacityForAvailableCards(int availableFreeSmallCards) {
    if (availableFreeSmallCards < 1) {
      throw ArgumentError.value(
        availableFreeSmallCards,
        'availableFreeSmallCards',
        'must include at least the request being placed',
      );
    }
    if (availableFreeSmallCards <= 4) return 4;
    if (availableFreeSmallCards == 5) return 5;
    return 6;
  }

  /// Chooses one layout from the pair for the selected capacity. nextInt(2)
  /// gives both approved variants equal probability, once per new sheet.
  static FreeSmallSheetTemplate chooseForAvailableCards({
    required int availableFreeSmallCards,
    required Random random,
  }) {
    final capacity = capacityForAvailableCards(availableFreeSmallCards);
    final pairOffset = switch (capacity) {
      4 => 0,
      5 => 2,
      6 => 4,
      _ => throw StateError('Unsupported Free/Small sheet capacity.'),
    };
    return approved[pairOffset + random.nextInt(2)];
  }
}

class PrintSheetOpenState {
  const PrintSheetOpenState({
    required this.sheetNumber,
    required this.templateId,
    required this.capacity,
    required this.usedSlots,
  });

  final int sheetNumber;
  final String templateId;
  final int capacity;
  final int usedSlots;

  int get remainingSlots => capacity - usedSlots;
}

class PrintSheetPlacement {
  const PrintSheetPlacement({
    required this.sheetNumber,
    required this.requestId,
    required this.templateId,
    required this.slotIndex,
    required this.capacity,
    required this.isStandalone,
    required this.rollBefore,
    required this.rollAfter,
    this.rolledSheetNumber,
  });

  final int sheetNumber;
  final String requestId;
  final String? templateId;
  final int slotIndex;
  final int capacity;
  final bool isStandalone;
  final bool rollBefore;
  final bool rollAfter;
  final int? rolledSheetNumber;
}

class PrintSheetRoll {
  const PrintSheetRoll({
    required this.sheetNumber,
    required this.templateId,
    required this.usedSlots,
    required this.capacity,
  });

  final int sheetNumber;
  final String templateId;
  final int usedSlots;
  final int capacity;
}

/// Assigns one request at a time to the currently open physical paper sheet.
///
/// Free and Small jobs share a selected T1-T6 sheet. A partly filled sheet
/// stays open between jobs; it is rolled only when full, pre-empted by a
/// Large+ job, or the LIVE session ends. Large+ jobs always use their own
/// standalone sheet. On opening a new combined sheet, the number of eligible
/// Free/Small jobs already waiting selects capacity: 1-4 -> 4 slots, 5 -> 5,
/// 6+ -> 6. One layout is then selected 50:50 from that capacity's approved
/// pair and remains fixed until the sheet is rolled.
class FreeSmallSheetSegmenter {
  FreeSmallSheetSegmenter({Random? random}) : _random = random ?? Random();

  final Random _random;

  _OpenSmallSheet? _openSheet;
  int _nextSheetNumber = 0;

  PrintSheetOpenState? get openSheet {
    final sheet = _openSheet;
    if (sheet == null) return null;
    return PrintSheetOpenState(
      sheetNumber: sheet.sheetNumber,
      templateId: sheet.template.templateId,
      capacity: sheet.template.capacity,
      usedSlots: sheet.usedSlots,
    );
  }

  PrintSheetPlacement placeCard({
    required String requestId,
    required PrintSheetRequestKind kind,

    /// Number of currently available Free/Small jobs, including this request.
    /// Required only when a new combined sheet must be opened.
    int? availableFreeSmallCards,
  }) {
    final cleanRequestId = requestId.trim();
    if (cleanRequestId.isEmpty) {
      throw ArgumentError.value(requestId, 'requestId', 'must not be empty');
    }

    if (kind == PrintSheetRequestKind.largeGift ||
        kind == PrintSheetRequestKind.veryLargeGift ||
        kind == PrintSheetRequestKind.superGift) {
      final previous = _openSheet;
      _openSheet = null;
      final sheetNumber = ++_nextSheetNumber;
      return PrintSheetPlacement(
        sheetNumber: sheetNumber,
        requestId: cleanRequestId,
        templateId: null,
        slotIndex: 1,
        capacity: 1,
        isStandalone: true,
        rollBefore: previous != null,
        rollAfter: true,
        rolledSheetNumber: previous?.sheetNumber,
      );
    }

    var sheet = _openSheet;
    if (sheet == null) {
      if (availableFreeSmallCards == null) {
        throw ArgumentError.notNull('availableFreeSmallCards');
      }
      final selected = FreeSmallSheetTemplate.chooseForAvailableCards(
        availableFreeSmallCards: availableFreeSmallCards,
        random: _random,
      );
      sheet = _OpenSmallSheet(
        sheetNumber: ++_nextSheetNumber,
        template: selected,
      );
      _openSheet = sheet;
    }

    final slotIndex = ++sheet.usedSlots;
    final isFull = slotIndex == sheet.template.capacity;
    if (isFull) _openSheet = null;

    return PrintSheetPlacement(
      sheetNumber: sheet.sheetNumber,
      requestId: cleanRequestId,
      templateId: sheet.template.templateId,
      slotIndex: slotIndex,
      capacity: sheet.template.capacity,
      isStandalone: false,
      rollBefore: false,
      rollAfter: isFull,
    );
  }

  /// Ends an incomplete Free/Small sheet when the LIVE session ends.
  /// Returns null when no combined sheet is currently open.
  PrintSheetRoll? endLive() {
    final sheet = _openSheet;
    if (sheet == null) return null;
    _openSheet = null;
    return PrintSheetRoll(
      sheetNumber: sheet.sheetNumber,
      templateId: sheet.template.templateId,
      usedSlots: sheet.usedSlots,
      capacity: sheet.template.capacity,
    );
  }
}

class _OpenSmallSheet {
  _OpenSmallSheet({
    required this.sheetNumber,
    required this.template,
  });

  final int sheetNumber;
  final FreeSmallSheetTemplate template;
  int usedSlots = 0;
}
