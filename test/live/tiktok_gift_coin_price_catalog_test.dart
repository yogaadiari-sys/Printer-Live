import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:pfp_printer/pfp_printer.dart';
import 'package:test/test.dart';

TikTokGiftCatalogHttpResponse catalogResponse(
  Map<String, Object?> body, {
  int statusCode = 200,
  bool exceedsSizeLimit = false,
}) {
  return TikTokGiftCatalogHttpResponse(
    statusCode: statusCode,
    bodyBytes: utf8.encode(jsonEncode(body)),
    exceedsSizeLimit: exceedsSizeLimit,
  );
}

class _MemoryCatalogCache implements TikTokGiftCatalogCacheStore {
  final Map<String, TikTokGiftCatalogCacheEntry> entries = {};

  @override
  Future<TikTokGiftCatalogCacheEntry?> readTikTokGiftCatalogCache(
    String region,
  ) async {
    return entries[region];
  }

  @override
  Future<void> writeTikTokGiftCatalogCache({
    required String region,
    required String payloadJson,
    required int fetchedAtMs,
  }) async {
    entries[region] = TikTokGiftCatalogCacheEntry(
      payloadJson: payloadJson,
      fetchedAtMs: fetchedAtMs,
    );
  }
}

Map<String, Object?> _catalogJson(List<Map<String, Object?>> gifts) => {
      'status_code': 0,
      'data': {'gifts': gifts},
    };

void main() {
  group('TikTok gift coin-price catalogue', () {
    test('uses one global Indonesia request with the proven browser profile',
        () async {
      final requests = <Uri>[];
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        fetcher: (uri, headers) async {
          requests.add(uri);
          expect(headers, {
            'Connection': 'keep-alive',
            'Cache-Control': 'max-age=0',
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
                    '(KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36',
            'Accept': 'text/html,application/json,application/protobuf',
            'Referer': 'https://www.tiktok.com/',
            'Origin': 'https://www.tiktok.com',
            'Accept-Language': 'id-ID,id;q=0.9,en-US;q=0.8,en;q=0.7',
            'Accept-Encoding': 'gzip, deflate',
            'Sec-Fetch-Site': 'same-site',
            'Sec-Fetch-Mode': 'cors',
            'Sec-Fetch-Dest': 'empty',
            'Sec-Fetch-Ua-Mobile': '?0',
            'Cookie': 'tt-target-idc=useast1a',
          });
          return catalogResponse(_catalogJson([
            {'id': 17359, 'name': 'Caterpillar Chaos', 'diamond_count': 149},
          ]));
        },
      );

      expect(requests, hasLength(1));
      final uri = requests.single;
      expect(uri.scheme, 'https');
      expect(uri.host, 'webcast.tiktok.com');
      expect(uri.path, '/webcast/gift/list/');
      expect(uri.queryParameters.length, 27);
      expect(uri.queryParameters, {
        'aid': '1988',
        'app_language': 'id',
        'app_name': 'tiktok_web',
        'browser_language': 'id-ID',
        'browser_name': 'Chrome',
        'browser_online': 'true',
        'browser_platform': 'Win32',
        'browser_version': '147.0.0.0',
        'cookie_enabled': 'true',
        'device_platform': 'web_pc',
        'focus_state': 'true',
        'from_page': '',
        'history_len': '8',
        'is_fullscreen': 'false',
        'is_page_visible': 'true',
        'screen_height': '1080',
        'screen_width': '1920',
        'tz_name': 'Asia/Jakarta',
        'channel': 'tiktok_web',
        'data_collection_enabled': 'true',
        'os': 'windows',
        'priority_region': 'ID',
        'region': 'ID',
        'user_is_login': 'false',
        'webcast_language': 'id',
        'msToken': '',
        'device_id': '74289163517028491635',
      });
      expect(uri.queryParameters.containsKey('room_id'), isFalse);
      expect(uri.queryParameters.containsKey('sys_region'), isFalse);
      expect(catalog.status, TikTokGiftCatalogStatus.available);
      expect(catalog.source, TikTokGiftCatalogSource.global);
      expect(catalog.region, 'ID');
      expect(catalog.giftCount, 1);
      expect(catalog.lookup(17359)!.coinPrice, 149);
      expect(catalog.lookup(17359)!.sourceDiamondCountPerUnit, 149);
      expect(catalog.lookup(17359)!.panelPriceVerified, isFalse);
      expect(catalog.lookup(17359)!.coinPriceSemanticsVerified, isTrue);
      expect(
        catalog.lookup(17359)!.coinPriceSemanticsEvidenceReference,
        contains('beetgames.com'),
      );
    });

    test('keeps only positive prices and rejects every duplicated gift ID',
        () async {
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        fetcher: (uri, headers) async => catalogResponse(_catalogJson([
          {'id': 17359, 'diamond_count': 149},
          {'id': 10716, 'diamond_count': 1},
          {'id': 99, 'diamond_count': 5},
          {'id': 99, 'diamond_count': 5},
          {'id': 100, 'diamond_count': 0},
          {'id': 101, 'diamond_count': -1},
          {'id': 102, 'diamond_count': 1.5},
          {'id': 103, 'diamond_count': '0'},
          {'id': 104, 'diamond_count': ' 7 '},
          {'id': 0, 'diamond_count': 9},
        ])),
      );

      expect(catalog.giftCount, 3);
      expect(catalog.lookup(17359)!.coinPrice, 149);
      expect(catalog.lookup(10716)!.coinPrice, 1);
      expect(catalog.lookup(104)!.coinPrice, 7);
      expect(catalog.lookup(99), isNull);
      expect(catalog.lookup(100), isNull);
      expect(catalog.lookup(101), isNull);
      expect(catalog.lookup(102), isNull);
      expect(catalog.lookup(103), isNull);
      expect(catalog.lookup(0), isNull);
    });

    test('rejects malformed catalogue structures and API failures', () async {
      final cases = <TikTokGiftCatalogHttpResponse>[
        catalogResponse({'status_code': 0, 'data': {}}),
        catalogResponse({
          'status_code': 0,
          'data': {'gifts': 'not-a-list'}
        }),
        catalogResponse({
          'data': {'gifts': []}
        }),
        catalogResponse({
          'status_code': 1,
          'data': {'gifts': []}
        }),
        TikTokGiftCatalogHttpResponse(
          statusCode: 200,
          bodyBytes: utf8.encode('{invalid-json'),
        ),
      ];

      for (var index = 0; index < cases.length; index++) {
        final catalog = await TikTokGiftCoinPriceCatalog.load(
          fetcher: (uri, headers) async => cases[index],
        );
        expect(catalog.giftCount, 0);
        expect(
          catalog.status,
          index == 3
              ? TikTokGiftCatalogStatus.rejected
              : TikTokGiftCatalogStatus.malformed,
        );
      }
    });

    test('rejects empty catalogues and enforces the streaming 8 MiB limit',
        () async {
      final empty = await TikTokGiftCoinPriceCatalog.load(
        fetcher: (uri, headers) async =>
            catalogResponse(_catalogJson(const [])),
      );
      expect(empty.status, TikTokGiftCatalogStatus.empty);

      final streamed = await TikTokGiftCatalogHttpResponse.fromStream(
        200,
        Stream<List<int>>.fromIterable([
          Uint8List(4 * 1024 * 1024),
          Uint8List(4 * 1024 * 1024),
          Uint8List(1),
        ]),
      );
      expect(streamed.exceedsSizeLimit, isTrue);
      expect(streamed.bodyBytes, isEmpty);

      final tooLarge = await TikTokGiftCoinPriceCatalog.load(
        fetcher: (uri, headers) async => TikTokGiftCatalogHttpResponse(
          statusCode: 200,
          bodyBytes: Uint8List(
            TikTokGiftCoinPriceCatalog.maxResponseBytes + 1,
          ),
        ),
      );
      expect(tooLarge.status, TikTokGiftCatalogStatus.malformed);
      expect(tooLarge.giftCount, 0);
    });

    test('maps HTTP rejection and unavailable statuses safely', () async {
      for (final status in [403, 429]) {
        final catalog = await TikTokGiftCoinPriceCatalog.load(
          fetcher: (uri, headers) async => TikTokGiftCatalogHttpResponse(
            statusCode: status,
            bodyBytes: const [],
          ),
        );
        expect(catalog.status, TikTokGiftCatalogStatus.rejected);
        expect(catalog.lookup(17359), isNull);
      }

      for (final status in [0, 404, 500, 503]) {
        final catalog = await TikTokGiftCoinPriceCatalog.load(
          fetcher: (uri, headers) async => TikTokGiftCatalogHttpResponse(
            statusCode: status,
            bodyBytes: const [],
          ),
        );
        expect(catalog.status, TikTokGiftCatalogStatus.unavailable);
        expect(catalog.lookup(17359), isNull);
      }
    });

    test('handles request timeout without accepting a price map', () async {
      final pending = Completer<TikTokGiftCatalogHttpResponse>();
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        requestTimeout: const Duration(milliseconds: 5),
        fetcher: (uri, headers) => pending.future,
      );

      expect(catalog.status, TikTokGiftCatalogStatus.unavailable);
      expect(catalog.giftCount, 0);
      expect(catalog.lookup(17359), isNull);
    });

    test('reuses fresh cache and refreshes an expired cache', () async {
      final cache = _MemoryCatalogCache();
      const now = 100000000;
      var networkCalls = 0;

      final initial = await TikTokGiftCoinPriceCatalog.load(
        cacheStore: cache,
        nowMs: now,
        fetcher: (uri, headers) async {
          networkCalls++;
          return catalogResponse(_catalogJson([
            {'id': 17359, 'diamond_count': 149},
          ]));
        },
      );
      expect(initial.source, TikTokGiftCatalogSource.global);
      expect(networkCalls, 1);

      final cached = await TikTokGiftCoinPriceCatalog.load(
        cacheStore: cache,
        nowMs: now + 1000,
        fetcher: (uri, headers) async {
          networkCalls++;
          throw StateError('A fresh cache should avoid the HTTP request.');
        },
      );
      expect(cached.source, TikTokGiftCatalogSource.cache);
      expect(cached.lookup(17359)!.coinPrice, 149);
      expect(networkCalls, 1);

      cache.entries['ID'] = TikTokGiftCatalogCacheEntry(
        payloadJson: cache.entries['ID']!.payloadJson,
        fetchedAtMs:
            now - TikTokGiftCoinPriceCatalog.defaultCacheTtl.inMilliseconds - 1,
      );
      final refreshed = await TikTokGiftCoinPriceCatalog.load(
        cacheStore: cache,
        nowMs: now + 2000,
        fetcher: (uri, headers) async {
          networkCalls++;
          return catalogResponse(_catalogJson([
            {'id': 17359, 'diamond_count': 150},
          ]));
        },
      );
      expect(refreshed.source, TikTokGiftCatalogSource.global);
      expect(refreshed.lookup(17359)!.coinPrice, 150);
      expect(networkCalls, 2);
    });

    test('does not use expired cache when refresh fails', () async {
      final cache = _MemoryCatalogCache();
      cache.entries['ID'] = const TikTokGiftCatalogCacheEntry(
        payloadJson:
            '{"version":1,"prices":[{"giftId":17359,"coinPrice":149}]}',
        fetchedAtMs: 1,
      );

      final catalog = await TikTokGiftCoinPriceCatalog.load(
        cacheStore: cache,
        nowMs: 1000000000,
        fetcher: (uri, headers) async => TikTokGiftCatalogHttpResponse(
          statusCode: 503,
          bodyBytes: const [],
        ),
      );

      expect(catalog.status, TikTokGiftCatalogStatus.unavailable);
      expect(catalog.source, isNull);
      expect(catalog.lookup(17359), isNull);
    });

    test('maps all 3 historical Indonesian gifts to their Coin prices',
        () async {
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        fetcher: (uri, headers) async => catalogResponse(_catalogJson([
          {'id': 17359, 'name': 'Caterpillar Chaos', 'diamond_count': 149},
          {'id': 10716, 'name': 'Blow a kiss', 'diamond_count': 1},
          {'id': 1546655, 'name': 'Nusantara Coin', 'diamond_count': 1},
        ])),
      );
      const samples = <int, int>{
        17359: 149,
        10716: 1,
        1546655: 1,
      };
      const names = <int, String>{
        17359: 'Caterpillar Chaos',
        10716: 'Blow a kiss',
        1546655: 'Nusantara Coin',
      };

      final processor = GiftEventProcessor(commonMsgIdVerified: true);
      final factory = PrintJobFactory(coinPrices: catalog);
      for (final sample in samples.entries) {
        final entry = catalog.lookup(sample.key);
        expect(entry, isNotNull);
        expect(entry!.sourceDiamondCountPerUnit, sample.value);
        expect(entry.coinPrice, sample.value);
        expect(entry.panelPriceVerified, isFalse);
        expect(entry.coinPriceSemanticsVerified, isTrue);

        final event = NormalizedGiftEvent(
          roomId: 'room-1',
          commonMsgId: 'historical-gift-${sample.key}',
          giftId: sample.key,
          giftName: names[sample.key]!,
          giftType: 4,
          repeatCount: 1,
          repeatEnd: 0,
          groupId: 0,
          senderUserId: 'sender-1',
          diamondCountPerUnit: sample.value,
        );
        final plan = processor.prepare(
          event,
          snapshot: GiftProcessorSnapshot(),
        );
        final job =
            factory.createJobs(event, plan, createdAtMs: sample.key).single;

        expect(job.individualCoinPrice, sample.value);
        expect(
          job.tier,
          sample.value == 149 ? GiftTier.large : GiftTier.small,
        );
        expect(job.status, PrintJobStatus.ready);
      }
    });

    test('does not assume non-Indonesian catalogue values are Coin prices',
        () async {
      final catalog = await TikTokGiftCoinPriceCatalog.load(
        region: 'US',
        fetcher: (uri, headers) async => catalogResponse(_catalogJson([
          {'id': 17359, 'name': 'Caterpillar Chaos', 'diamond_count': 149},
        ])),
      );
      final entry = catalog.lookup(17359);
      expect(entry, isNotNull);
      expect(entry!.panelPriceVerified, isFalse);
      expect(entry.coinPriceSemanticsVerified, isFalse);
      expect(entry.coinPriceSemanticsEvidenceReference, isEmpty);

      final event = NormalizedGiftEvent(
        roomId: 'room-us',
        commonMsgId: 'us-catalog-candidate',
        giftId: 17359,
        giftName: 'Caterpillar Chaos',
        giftType: 4,
        repeatCount: 1,
        repeatEnd: 0,
        groupId: 0,
        senderUserId: 'sender-1',
        diamondCountPerUnit: 149,
      );
      final plan = GiftEventProcessor(commonMsgIdVerified: true).prepare(
        event,
        snapshot: GiftProcessorSnapshot(),
      );
      final job = PrintJobFactory(coinPrices: catalog)
          .createJobs(event, plan, createdAtMs: 1)
          .single;
      expect(job.individualCoinPrice, isNull);
      expect(job.tier, isNull);
      expect(job.status, PrintJobStatus.awaitingCoinPrice);
    });
  });
}
