import 'dart:math';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:test/test.dart';

NormalizedGiftEvent event({
  int giftId = 7,
  int? diamondCount = 5,
  int repeatCount = 1,
  int giftType = 0,
  int groupId = 0,
  String messageId = 'm-1',
}) {
  return NormalizedGiftEvent(
    roomId: 'room-1',
    commonMsgId: messageId,
    commonLogId: 'common-log',
    giftLogId: 'gift-log',
    orderId: 'order-1',
    responseMessageMsgId: 'response-msg',
    pushFrameLogId: 'push-frame',
    giftId: giftId,
    giftName: 'Gift',
    giftType: giftType,
    repeatCount: repeatCount,
    repeatEnd: 0,
    groupId: groupId,
    senderUserId: 'sender-1',
    diamondCountPerUnit: diamondCount,
  );
}

void main() {
  group('PrintJob contract', () {
    test('uses accepted default thresholds without combo multiplication', () {
      const thresholds = GiftThresholds();
      expect(thresholds.tierForPrice(1), GiftTier.small);
      expect(thresholds.tierForPrice(49), GiftTier.small);
      expect(thresholds.tierForPrice(50), GiftTier.large);
      expect(thresholds.tierForPrice(299), GiftTier.large);
      expect(thresholds.tierForPrice(300), GiftTier.veryLarge);
      expect(thresholds.tierForPrice(499), GiftTier.veryLarge);
      expect(thresholds.tierForPrice(500), GiftTier.superGift);
      expect(thresholds.tierForPrice(0), isNull);
      expect(thresholds.tierForPrice(null), isNull);
    });

    test('rejects overlapping or unordered threshold settings', () {
      expect(
        () => const GiftThresholds(
          smallMax: 49,
          largeMax: 49,
          veryLargeMax: 499,
        ).validate(),
        throwsArgumentError,
      );
    });

    test('creates one stable PrintJob for each newly observed gift unit', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final first = processor.prepare(
        event(
          giftType: 1,
          groupId: 77,
          repeatCount: 1,
          messageId: 'combo-a',
        ),
        snapshot: GiftProcessorSnapshot(),
      );
      final second = processor.prepare(
        event(
          giftType: 1,
          groupId: 77,
          repeatCount: 3,
          messageId: 'combo-b',
        ),
        snapshot: first.nextSnapshot,
      );
      final factory = PrintJobFactory(random: Random(4));
      final jobs = factory.createJobs(
        event(
          giftType: 1,
          groupId: 77,
          repeatCount: 3,
          messageId: 'combo-b',
        ),
        second,
        createdAtMs: 123,
      );

      expect(second.giftUnits, 2);
      expect(jobs, hasLength(2));
      expect(jobs.map((job) => job.unitOrdinal), [2, 3]);
      expect(jobs.map((job) => job.id).toSet(), hasLength(2));
      expect(
          jobs.every((job) => job.status == PrintJobStatus.awaitingCoinPrice),
          isTrue);
      expect(
          jobs.every((job) => job.tier == null && job.profile == null), isTrue);
    });

    test('maps price only when gift ID and source value match verified entry',
        () {
      final catalog = MapGiftCoinPriceCatalog([
        const VerifiedGiftCoinPrice(
          giftId: 7,
          coinPrice: 50,
          sourceDiamondCountPerUnit: 5,
          panelPriceVerified: true,
          evidenceReference: 'test-fixture-only',
        ),
      ]);
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final plan = processor.prepare(
        event(messageId: 'price-match'),
        snapshot: GiftProcessorSnapshot(),
      );
      final factory = PrintJobFactory(
        coinPrices: catalog,
        random: Random(1),
      );
      final matching = factory
          .createJobs(
            event(messageId: 'price-match'),
            plan,
            createdAtMs: 1,
          )
          .single;
      final mismatching = factory
          .createJobs(
            event(messageId: 'price-mismatch', diamondCount: 6),
            processor.prepare(
              event(messageId: 'price-mismatch', diamondCount: 6),
              snapshot: GiftProcessorSnapshot(),
            ),
            createdAtMs: 2,
          )
          .single;

      expect(matching.individualCoinPrice, 50);
      expect(matching.tier, GiftTier.large);
      expect(matching.profile!.primaryTemplateId,
          anyOf('04_large_spotlight', '05_large_comet'));
      expect(matching.profile!.dedicationTemplateId, '10_dedication_large');
      expect(matching.status, PrintJobStatus.ready);

      expect(mismatching.individualCoinPrice, isNull);
      expect(mismatching.tier, isNull);
      expect(mismatching.profile, isNull);
      expect(mismatching.status, PrintJobStatus.awaitingCoinPrice);
    });

    test('maps Very Large and Super tiers to their approved dedication pages',
        () {
      final catalog = MapGiftCoinPriceCatalog([
        const VerifiedGiftCoinPrice(
          giftId: 7,
          coinPrice: 300,
          sourceDiamondCountPerUnit: 5,
          panelPriceVerified: true,
          evidenceReference: 'test-fixture-only',
        ),
        const VerifiedGiftCoinPrice(
          giftId: 8,
          coinPrice: 500,
          sourceDiamondCountPerUnit: 8,
          panelPriceVerified: true,
          evidenceReference: 'test-fixture-only',
        ),
      ]);
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final factory = PrintJobFactory(
        coinPrices: catalog,
        random: Random(3),
      );

      final veryLargeEvent = event(
        giftId: 7,
        diamondCount: 5,
        messageId: 'very-large-profile',
      );
      final veryLarge = factory
          .createJobs(
            veryLargeEvent,
            processor.prepare(
              veryLargeEvent,
              snapshot: GiftProcessorSnapshot(),
            ),
            createdAtMs: 3,
          )
          .single;
      expect(veryLarge.tier, GiftTier.veryLarge);
      expect(
        veryLarge.profile!.primaryTemplateId,
        anyOf('06_very_large_emerald', '07_very_large_diamond'),
      );
      expect(
        veryLarge.profile!.dedicationTemplateId,
        '11_dedication_very_large',
      );

      final superEvent = event(
        giftId: 8,
        diamondCount: 8,
        messageId: 'super-profile',
      );
      final superJob = factory
          .createJobs(
            superEvent,
            processor.prepare(
              superEvent,
              snapshot: GiftProcessorSnapshot(),
            ),
            createdAtMs: 4,
          )
          .single;
      expect(superJob.tier, GiftTier.superGift);
      expect(
        superJob.profile!.primaryTemplateId,
        anyOf('08_super_ruby_crown', '09_super_ruby_flourish'),
      );
      expect(
        superJob.profile!.dedicationTemplateId,
        '12_dedication_super',
      );
    });

    test('does not resolve an unmatched gift ID or nonpositive source price',
        () {
      final catalog = MapGiftCoinPriceCatalog([
        const VerifiedGiftCoinPrice(
          giftId: 7,
          coinPrice: 50,
          sourceDiamondCountPerUnit: 5,
          panelPriceVerified: true,
          evidenceReference: 'test-fixture-only',
        ),
        const VerifiedGiftCoinPrice(
          giftId: 8,
          coinPrice: 60,
          sourceDiamondCountPerUnit: 0,
          panelPriceVerified: true,
          evidenceReference: 'test-fixture-only',
        ),
        const VerifiedGiftCoinPrice(
          giftId: 9,
          coinPrice: 70,
          sourceDiamondCountPerUnit: -1,
          panelPriceVerified: true,
          evidenceReference: 'test-fixture-only',
        ),
      ]);
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final factory = PrintJobFactory(coinPrices: catalog);
      final invalidEvents = [
        event(giftId: 10, diamondCount: 5, messageId: 'unknown-gift-id'),
        event(giftId: 8, diamondCount: 0, messageId: 'zero-source-price'),
        event(giftId: 9, diamondCount: -1, messageId: 'negative-source-price'),
      ];

      for (final sourceEvent in invalidEvents) {
        final plan = processor.prepare(
          sourceEvent,
          snapshot: GiftProcessorSnapshot(),
        );
        final job = factory
            .createJobs(
              sourceEvent,
              plan,
              createdAtMs: 5,
            )
            .single;
        expect(job.individualCoinPrice, isNull);
        expect(job.tier, isNull);
        expect(job.profile, isNull);
        expect(job.status, PrintJobStatus.awaitingCoinPrice);
      }
    });

    test('keeps all six transport IDs separate in the PrintJob', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final source = event(messageId: 'six-ids');
      final plan = processor.prepare(
        source,
        snapshot: GiftProcessorSnapshot(),
      );
      final job = PrintJobFactory()
          .createJobs(
            source,
            plan,
            createdAtMs: 20,
          )
          .single;

      expect(job.commonMsgId, 'six-ids');
      expect(job.commonLogId, 'common-log');
      expect(job.giftLogId, 'gift-log');
      expect(job.orderId, 'order-1');
      expect(job.responseMessageMsgId, 'response-msg');
      expect(job.pushFrameLogId, 'push-frame');
    });

    test('selects profile from approved pair and keeps it in job data', () {
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final plan = processor.prepare(
        event(messageId: 'small-profile'),
        snapshot: GiftProcessorSnapshot(),
      );
      final factory = PrintJobFactory(
        coinPrices: MapGiftCoinPriceCatalog([
          const VerifiedGiftCoinPrice(
            giftId: 7,
            coinPrice: 49,
            sourceDiamondCountPerUnit: 5,
            panelPriceVerified: true,
            evidenceReference: 'test-fixture-only',
          ),
        ]),
        random: Random(7),
      );
      final job = factory
          .createJobs(
            event(messageId: 'small-profile'),
            plan,
            createdAtMs: 10,
          )
          .single;

      expect(job.tier, GiftTier.small);
      expect(job.profile!.dedicationTemplateId, isNull);
      expect(
        job.profile!.primaryTemplateId,
        anyOf('02_small_rose', '03_small_ribbon'),
      );
      final restored = PrintJob.fromJson(job.toJson());
      expect(restored.id, job.id);
      expect(
          restored.profile!.primaryTemplateId, job.profile!.primaryTemplateId);
      expect(restored.individualCoinPrice, 49);
    });
  });
}
