import 'dart:convert';
import 'dart:math';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:test/test.dart';

TikTokGiftCatalogHttpResponse catalogResponse(Map<String, Object?> body) {
  return TikTokGiftCatalogHttpResponse(
    statusCode: 200,
    bodyBytes: utf8.encode(jsonEncode(body)),
  );
}

NormalizedGiftEvent giftEvent({
  int giftId = 17359,
  int diamondCount = 149,
  String messageId = 'price-check',
}) {
  return NormalizedGiftEvent(
    roomId: 'room-1',
    commonMsgId: messageId,
    giftId: giftId,
    giftName: 'Caterpillar Chaos',
    giftType: 4,
    repeatCount: 1,
    repeatEnd: 0,
    groupId: 0,
    senderUserId: 'sender-1',
    diamondCountPerUnit: diamondCount,
  );
}

void main() {
  group('TikTok gift coin-price catalogue', () {
    test('uses a room catalogue when it contains unambiguous gift prices',
        () async {
      final requests = <Uri>[];
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        roomId: ' room-123 ',
        fetcher: (uri, headers) async {
          requests.add(uri);
          expect(headers['Accept'], 'application/json');
          expect(
            headers.keys.map((key) => key.toLowerCase()),
            isNot(contains('cookie')),
          );
          expect(
            headers.keys.map((key) => key.toLowerCase()),
            isNot(contains('authorization')),
          );
          return catalogResponse({
            'status_code': 0,
            'data': {
              'gifts': [
                {'id': 5655, 'name': 'Rose', 'diamond_count': 1},
                {
                  'id': 17359,
                  'name': 'Caterpillar Chaos',
                  'diamond_count': 149,
                },
                {'id': 99, 'name': 'Duplicate A', 'diamond_count': 5},
                {'id': 99, 'name': 'Duplicate B', 'diamond_count': 5},
                {'id': 100, 'name': 'Invalid', 'diamond_count': 0},
              ],
            },
          });
        },
      );

      expect(catalog.status, TikTokGiftCatalogStatus.available);
      expect(catalog.source, TikTokGiftCatalogSource.room);
      expect(catalog.region, 'ID');
      expect(catalog.giftCount, 2);
      expect(catalog.lookup(5655)!.coinPrice, 1);
      expect(catalog.lookup(17359)!.coinPrice, 149);
      expect(catalog.lookup(17359)!.sourceDiamondCountPerUnit, 149);
      expect(catalog.lookup(99), isNull);
      expect(catalog.lookup(100), isNull);
      expect(requests, hasLength(1));
      expect(requests.single.queryParameters['room_id'], 'room-123');
    });

    test('falls back to the Indonesia region catalogue and reads pages gifts',
        () async {
      final requests = <Uri>[];
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        roomId: 'room-123',
        fetcher: (uri, headers) async {
          requests.add(uri);
          if (uri.queryParameters.containsKey('room_id')) {
            return catalogResponse({
              'status_code': 0,
              'data': {'gifts': []},
            });
          }
          expect(headers['Accept'], 'application/json');
          expect(headers.keys.map((key) => key.toLowerCase()),
              isNot(contains('cookie')));
          return catalogResponse({
            'status_code': 0,
            'data': {
              'pages': [
                {
                  'gifts': [
                    {
                      'id': '17359',
                      'name': 'Caterpillar Chaos',
                      'diamond_count': '149',
                    },
                    {
                      'id': 10716,
                      'name': 'Blow a kiss',
                      'diamond_count': 1,
                    },
                  ],
                },
              ],
            },
          });
        },
      );

      expect(catalog.status, TikTokGiftCatalogStatus.available);
      expect(catalog.source, TikTokGiftCatalogSource.region);
      expect(catalog.giftCount, 2);
      expect(catalog.lookup(17359)!.coinPrice, 149);
      expect(catalog.lookup(10716)!.coinPrice, 1);
      expect(requests, hasLength(2));
      expect(requests[1].queryParameters, {
        'aid': '1988',
        'app_language': 'id-ID',
        'region': 'ID',
        'sys_region': 'ID',
      });
      expect(requests[1].queryParameters.containsKey('room_id'), isFalse);
    });

    test('returns no price when both catalogue sources are unusable', () async {
      final requests = <Uri>[];
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        roomId: 'room-123',
        fetcher: (uri, headers) async {
          requests.add(uri);
          return TikTokGiftCatalogHttpResponse(
            statusCode: uri.queryParameters.containsKey('room_id') ? 200 : 403,
            bodyBytes: const [],
          );
        },
      );

      expect(catalog.status, TikTokGiftCatalogStatus.rejected);
      expect(catalog.source, isNull);
      expect(catalog.giftCount, 0);
      expect(catalog.lookup(17359), isNull);
      expect(requests, hasLength(2));
    });

    test('only readies a PrintJob when gift ID and event value both match',
        () async {
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        roomId: '',
        fetcher: (uri, headers) async => catalogResponse({
          'status_code': 0,
          'data': {
            'gifts': [
              {
                'id': 17359,
                'name': 'Caterpillar Chaos',
                'diamond_count': 149,
              },
            ],
          },
        }),
      );
      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final factory = PrintJobFactory(
        coinPrices: catalog,
        random: Random(1),
      );

      final matchingEvent = giftEvent();
      final matching = factory
          .createJobs(
            matchingEvent,
            processor.prepare(
              matchingEvent,
              snapshot: GiftProcessorSnapshot(),
            ),
            createdAtMs: 1,
          )
          .single;

      final mismatchingEvent = giftEvent(
        diamondCount: 150,
        messageId: 'price-mismatch',
      );
      final mismatching = factory
          .createJobs(
            mismatchingEvent,
            processor.prepare(
              mismatchingEvent,
              snapshot: GiftProcessorSnapshot(),
            ),
            createdAtMs: 2,
          )
          .single;

      expect(matching.individualCoinPrice, 149);
      expect(matching.tier, GiftTier.large);
      expect(matching.status, PrintJobStatus.ready);
      expect(mismatching.individualCoinPrice, isNull);
      expect(mismatching.tier, isNull);
      expect(mismatching.status, PrintJobStatus.awaitingCoinPrice);
    });
  });
}
