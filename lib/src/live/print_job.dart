import 'dart:convert';
import 'dart:math';

import 'gift_event_processor.dart';
import 'normalized_gift_event.dart';

enum GiftTier {
  small,
  large,
  veryLarge,
  superGift,
}

enum PrintJobKind { gift, freeActivity }

enum PrintJobStatus {
  awaitingCoinPrice,
  ready,
  waiting,
  active,
  completed,
  failed,
  cancelled,
}

/// Editable defaults are the accepted thresholds. Settings can later supply
/// different upper bounds without changing the PrintJob contract.
class GiftThresholds {
  const GiftThresholds({
    this.smallMax = 49,
    this.largeMax = 299,
    this.veryLargeMax = 499,
  });

  final int smallMax;
  final int largeMax;
  final int veryLargeMax;

  void validate() {
    if (smallMax < 1 || largeMax <= smallMax || veryLargeMax <= largeMax) {
      throw ArgumentError(
        'Gift thresholds must be positive and strictly increasing.',
      );
    }
  }

  GiftTier? tierForPrice(int? individualCoinPrice) {
    if (individualCoinPrice == null || individualCoinPrice <= 0) {
      return null;
    }
    if (individualCoinPrice <= smallMax) return GiftTier.small;
    if (individualCoinPrice <= largeMax) return GiftTier.large;
    if (individualCoinPrice <= veryLargeMax) return GiftTier.veryLarge;
    return GiftTier.superGift;
  }
}

class PrintCardProfile {
  const PrintCardProfile({
    required this.primaryTemplateId,
    this.dedicationTemplateId,
  });

  final String primaryTemplateId;
  final String? dedicationTemplateId;

  Map<String, Object?> toJson() => {
        'primaryTemplateId': primaryTemplateId,
        'dedicationTemplateId': dedicationTemplateId,
      };

  factory PrintCardProfile.fromJson(Map<String, dynamic> json) {
    return PrintCardProfile(
      primaryTemplateId: json['primaryTemplateId'] as String,
      dedicationTemplateId: json['dedicationTemplateId'] as String?,
    );
  }
}

/// A coin price may enter the print pipeline only through a mapping that has
/// already been checked against the same giftId and its panel/catalog price.
/// sourceDiamondCountPerUnit must match the raw event value; it is not itself
/// treated as a Coins price.
class VerifiedGiftCoinPrice {
  const VerifiedGiftCoinPrice({
    required this.giftId,
    required this.coinPrice,
    required this.sourceDiamondCountPerUnit,
    required this.evidenceReference,
    this.panelPriceVerified = false,
    this.coinPriceSemanticsVerified = false,
    this.coinPriceSemanticsEvidenceReference = '',
  });

  final int giftId;
  final int coinPrice;
  final int sourceDiamondCountPerUnit;
  final String evidenceReference;

  /// True only after comparison with the visible Coins gift panel.
  final bool panelPriceVerified;

  /// True when independent regional evidence corroborates that the source
  /// catalogue's diamond_count field represents viewer-facing Coin cost.
  /// This is not a claim that this gift was inspected in the user's panel.
  final bool coinPriceSemanticsVerified;

  /// Source references supporting the catalog-field-to-Coin mapping.
  final String coinPriceSemanticsEvidenceReference;

  bool get hasVerifiedCoinPriceBasis =>
      panelPriceVerified ||
      (coinPriceSemanticsVerified &&
          coinPriceSemanticsEvidenceReference.trim().isNotEmpty);
}

abstract interface class GiftCoinPriceCatalog {
  VerifiedGiftCoinPrice? lookup(int giftId);
}

class EmptyGiftCoinPriceCatalog implements GiftCoinPriceCatalog {
  const EmptyGiftCoinPriceCatalog();

  @override
  VerifiedGiftCoinPrice? lookup(int giftId) => null;
}

/// A manually validated local map can be supplied later, after real LIVE and
/// panel evidence exists. No speculative/default values are provided here.
class MapGiftCoinPriceCatalog implements GiftCoinPriceCatalog {
  MapGiftCoinPriceCatalog(Iterable<VerifiedGiftCoinPrice> prices)
      : _prices = {
          for (final price in prices) price.giftId: price,
        };

  final Map<int, VerifiedGiftCoinPrice> _prices;

  @override
  VerifiedGiftCoinPrice? lookup(int giftId) => _prices[giftId];
}

/// One PrintJob represents exactly one newly observed gift unit.
///
/// A combo delta of N creates N jobs. This preserves per-card 50:50 template
/// selection and lets the later small/free sheet segmenter group eligible
/// jobs without changing event identity or the price priority of each unit.
/// Large+ dedication remains part of the same gift job as a second fixed page.
class PrintJob {
  const PrintJob({
    this.kind = PrintJobKind.gift,
    required this.id,
    required this.sourceMessageKey,
    required this.roomId,
    this.commonMsgId,
    this.giftId,
    this.giftName,
    this.unitOrdinal = 1,
    this.sourceDiamondCountPerUnit,
    this.freeActivityKind,
    this.viewerSessionHash,
    this.likeMilestone,
    required this.createdAtMs,
    required this.status,
    this.commonLogId,
    this.giftLogId,
    this.orderId,
    this.responseMessageMsgId,
    this.pushFrameLogId,
    this.queueSequence,
    this.senderUserId,
    this.senderUsername,
    this.senderDisplayName,
    this.individualCoinPrice,
    this.tier,
    this.profile,
  });

  final PrintJobKind kind;
  final String id;
  final String sourceMessageKey;
  final String roomId;
  final String? commonMsgId;
  final String? commonLogId;
  final String? giftLogId;
  final String? orderId;
  final String? responseMessageMsgId;
  final String? pushFrameLogId;
  final int? queueSequence;
  final int? giftId;
  final String? giftName;
  final String? senderUserId;
  final String? senderUsername;
  final String? senderDisplayName;

  /// Cumulative unit position inside the combo, or 1 for non-combo gifts.
  final int unitOrdinal;

  /// Raw payload metadata only. Never use this field for queue priority/tier.
  final int? sourceDiamondCountPerUnit;

  /// Present only for Free activity jobs and contains no raw viewer identity.
  final String? freeActivityKind;
  final String? viewerSessionHash;
  final int? likeMilestone;

  /// Null until giftId and per-unit source value have a verified Coins match.
  final int? individualCoinPrice;
  final GiftTier? tier;
  final PrintCardProfile? profile;
  final PrintJobStatus status;
  final int createdAtMs;

  Map<String, Object?> toJson() => {
        'kind': kind.name,
        'id': id,
        'sourceMessageKey': sourceMessageKey,
        'roomId': roomId,
        'commonMsgId': commonMsgId,
        'commonLogId': commonLogId,
        'giftLogId': giftLogId,
        'orderId': orderId,
        'responseMessageMsgId': responseMessageMsgId,
        'pushFrameLogId': pushFrameLogId,
        'queueSequence': queueSequence,
        'giftId': giftId,
        'giftName': giftName,
        'freeActivityKind': freeActivityKind,
        'viewerSessionHash': viewerSessionHash,
        'likeMilestone': likeMilestone,
        'senderUserId': senderUserId,
        'senderUsername': senderUsername,
        'senderDisplayName': senderDisplayName,
        'unitOrdinal': unitOrdinal,
        'sourceDiamondCountPerUnit': sourceDiamondCountPerUnit,
        'individualCoinPrice': individualCoinPrice,
        'tier': tier == GiftTier.superGift ? 'super' : tier?.name,
        'profile': profile?.toJson(),
        'status': status.name,
        'createdAtMs': createdAtMs,
      };

  PrintJob withQueueSequence(int sequence) => PrintJob(
        kind: kind,
        id: id,
        sourceMessageKey: sourceMessageKey,
        roomId: roomId,
        commonMsgId: commonMsgId,
        commonLogId: commonLogId,
        giftLogId: giftLogId,
        orderId: orderId,
        responseMessageMsgId: responseMessageMsgId,
        pushFrameLogId: pushFrameLogId,
        queueSequence: sequence,
        giftId: giftId,
        giftName: giftName,
        freeActivityKind: freeActivityKind,
        viewerSessionHash: viewerSessionHash,
        likeMilestone: likeMilestone,
        senderUserId: senderUserId,
        senderUsername: senderUsername,
        senderDisplayName: senderDisplayName,
        unitOrdinal: unitOrdinal,
        sourceDiamondCountPerUnit: sourceDiamondCountPerUnit,
        individualCoinPrice: individualCoinPrice,
        tier: tier,
        profile: profile,
        status: status,
        createdAtMs: createdAtMs,
      );

  factory PrintJob.fromJson(Map<String, dynamic> json) {
    final rawProfile = json['profile'];
    final profile = rawProfile is Map
        ? PrintCardProfile.fromJson(Map<String, dynamic>.from(rawProfile))
        : null;
    return PrintJob(
      kind: _parsePrintJobKind(json['kind']),
      id: json['id'] as String,
      sourceMessageKey: json['sourceMessageKey'] as String,
      roomId: json['roomId'] as String,
      commonMsgId: json['commonMsgId'] as String?,
      commonLogId: json['commonLogId'] as String?,
      giftLogId: json['giftLogId'] as String?,
      orderId: json['orderId'] as String?,
      responseMessageMsgId: json['responseMessageMsgId'] as String?,
      pushFrameLogId: json['pushFrameLogId'] as String?,
      queueSequence: json['queueSequence'] as int?,
      giftId: json['giftId'] as int?,
      giftName: json['giftName'] as String?,
      freeActivityKind: json['freeActivityKind'] as String?,
      viewerSessionHash: json['viewerSessionHash'] as String?,
      likeMilestone: json['likeMilestone'] as int?,
      senderUserId: json['senderUserId'] as String?,
      senderUsername: json['senderUsername'] as String?,
      senderDisplayName: json['senderDisplayName'] as String?,
      unitOrdinal: json['unitOrdinal'] as int,
      sourceDiamondCountPerUnit: json['sourceDiamondCountPerUnit'] as int?,
      individualCoinPrice: json['individualCoinPrice'] as int?,
      tier: _parseGiftTier(json['tier']),
      profile: profile,
      status: _parsePrintJobStatus(json['status']),
      createdAtMs: json['createdAtMs'] as int,
    );
  }
}

class PrintJobFactory {
  PrintJobFactory({
    GiftCoinPriceCatalog? coinPrices,
    this.thresholds = const GiftThresholds(),
    Random? random,
  })  : coinPrices = coinPrices ?? const EmptyGiftCoinPriceCatalog(),
        _random = random ?? Random() {
    thresholds.validate();
  }

  final GiftCoinPriceCatalog coinPrices;
  final GiftThresholds thresholds;
  final Random _random;

  List<PrintJob> createJobs(
    NormalizedGiftEvent event,
    GiftProcessingPlan plan, {
    required int createdAtMs,
  }) {
    if (plan.giftUnits <= 0) return const [];
    final sourceMessageKey = plan.messageKey;
    final firstOrdinal = plan.firstUnitOrdinal;
    final commonMsgId = event.commonMsgId?.trim();
    if (sourceMessageKey == null ||
        firstOrdinal == null ||
        commonMsgId == null ||
        commonMsgId.isEmpty) {
      throw StateError(
          'A printable gift unit requires a verified message key.');
    }

    final verifiedPrice = _verifiedPriceFor(event);
    final coinPrice = verifiedPrice?.coinPrice;
    final tier = thresholds.tierForPrice(coinPrice);
    final isPriceReady = tier != null;
    final jobs = <PrintJob>[];

    for (var offset = 0; offset < plan.giftUnits; offset++) {
      final unitOrdinal = firstOrdinal + offset;
      // Each individual card draws once from its tier's 50:50 pair.
      final profile = isPriceReady ? _profileFor(tier) : null;
      jobs.add(
        PrintJob(
          id: stableJobId(sourceMessageKey, unitOrdinal),
          sourceMessageKey: sourceMessageKey,
          roomId: event.roomId.trim(),
          commonMsgId: commonMsgId,
          commonLogId: event.commonLogId,
          giftLogId: event.giftLogId,
          orderId: event.orderId,
          responseMessageMsgId: event.responseMessageMsgId,
          pushFrameLogId: event.pushFrameLogId,
          giftId: event.giftId,
          giftName: event.giftName,
          senderUserId: event.senderUserId,
          senderUsername: event.senderUsername,
          senderDisplayName: event.senderDisplayName,
          unitOrdinal: unitOrdinal,
          sourceDiamondCountPerUnit: event.diamondCountPerUnit,
          individualCoinPrice: coinPrice,
          tier: tier,
          profile: profile,
          status: isPriceReady
              ? PrintJobStatus.ready
              : PrintJobStatus.awaitingCoinPrice,
          createdAtMs: createdAtMs,
        ),
      );
    }

    return List.unmodifiable(jobs);
  }

  VerifiedGiftCoinPrice? _verifiedPriceFor(NormalizedGiftEvent event) {
    final match = coinPrices.lookup(event.giftId);
    if (match == null ||
        match.giftId != event.giftId ||
        match.coinPrice <= 0 ||
        !match.hasVerifiedCoinPriceBasis ||
        match.sourceDiamondCountPerUnit <= 0 ||
        match.evidenceReference.trim().isEmpty ||
        event.diamondCountPerUnit == null ||
        event.diamondCountPerUnit! <= 0 ||
        match.sourceDiamondCountPerUnit != event.diamondCountPerUnit) {
      return null;
    }
    return match;
  }

  PrintCardProfile _profileFor(GiftTier tier) {
    final List<String> pair;
    String? dedication;
    switch (tier) {
      case GiftTier.small:
        pair = const ['02_small_rose', '03_small_ribbon'];
        break;
      case GiftTier.large:
        pair = const ['04_large_spotlight', '05_large_comet'];
        dedication = '10_dedication_large';
        break;
      case GiftTier.veryLarge:
        pair = const ['06_very_large_emerald', '07_very_large_diamond'];
        dedication = '11_dedication_very_large';
        break;
      case GiftTier.superGift:
        pair = const ['08_super_ruby_crown', '09_super_ruby_flourish'];
        dedication = '12_dedication_super';
        break;
    }
    final selected = pair[_random.nextInt(2)];
    return PrintCardProfile(
      primaryTemplateId: selected,
      dedicationTemplateId: dedication,
    );
  }

  static String stableJobId(String sourceMessageKey, int unitOrdinal) {
    final encoded = base64Url.encode(
      utf8.encode(jsonEncode([sourceMessageKey, unitOrdinal])),
    );
    return 'gift-' + encoded.replaceAll('=', '');
  }
}

PrintJobKind _parsePrintJobKind(Object? value) {
  if (value == null) {
    // Older persisted payloads are Gift jobs without an explicit discriminator.
    return PrintJobKind.gift;
  }
  if (value is String) {
    for (final kind in PrintJobKind.values) {
      if (kind.name == value) return kind;
    }
  }
  throw FormatException('Unknown PrintJob kind: ' + value.toString());
}

GiftTier? _parseGiftTier(Object? value) {
  if (value == 'super') return GiftTier.superGift;
  if (value is! String) return null;
  for (final tier in GiftTier.values) {
    if (tier.name == value) return tier;
  }
  return null;
}

PrintJobStatus _parsePrintJobStatus(Object? value) {
  if (value is String) {
    for (final status in PrintJobStatus.values) {
      if (status.name == value) return status;
    }
  }
  throw FormatException('Unknown PrintJob status: ' + value.toString());
}
