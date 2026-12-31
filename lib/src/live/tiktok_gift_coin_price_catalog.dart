import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'print_job.dart';

const _maxTikTokGiftCatalogResponseBytes = 8 * 1024 * 1024;

enum TikTokGiftCatalogStatus {
  available,
  empty,
  rejected,
  malformed,
  unavailable,
}

enum TikTokGiftCatalogSource {
  global,
  cache,
}

class TikTokGiftCatalogHttpResponse {
  TikTokGiftCatalogHttpResponse({
    required this.statusCode,
    required List<int> bodyBytes,
    this.exceedsSizeLimit = false,
  }) : bodyBytes = Uint8List.fromList(bodyBytes);

  final int statusCode;
  final Uint8List bodyBytes;
  final bool exceedsSizeLimit;

  /// Reads a response stream and stops retaining data as soon as it exceeds
  /// the hard byte limit. The production HTTP path and fake-stream tests share
  /// this exact reader.
  static Future<TikTokGiftCatalogHttpResponse> fromStream(
    int statusCode,
    Stream<List<int>> chunks,
  ) async {
    final builder = BytesBuilder(copy: false);
    var receivedBytes = 0;

    await for (final chunk in chunks) {
      receivedBytes += chunk.length;
      if (receivedBytes > _maxTikTokGiftCatalogResponseBytes) {
        return TikTokGiftCatalogHttpResponse(
          statusCode: statusCode,
          bodyBytes: const [],
          exceedsSizeLimit: true,
        );
      }
      builder.add(chunk);
    }

    return TikTokGiftCatalogHttpResponse(
      statusCode: statusCode,
      bodyBytes: builder.takeBytes(),
    );
  }
}

typedef TikTokGiftCatalogFetcher = Future<TikTokGiftCatalogHttpResponse>
    Function(Uri uri, Map<String, String> headers);

class TikTokGiftCatalogCacheEntry {
  const TikTokGiftCatalogCacheEntry({
    required this.payloadJson,
    required this.fetchedAtMs,
  });

  final String payloadJson;
  final int fetchedAtMs;
}

abstract interface class TikTokGiftCatalogCacheStore {
  Future<TikTokGiftCatalogCacheEntry?> readTikTokGiftCatalogCache(
    String region,
  );

  Future<void> writeTikTokGiftCatalogCache({
    required String region,
    required String payloadJson,
    required int fetchedAtMs,
  });
}

/// Loads TikTok's global gift catalogue and keeps its candidate prices locally.
///
/// Catalog values are not considered panel-verified. They remain candidates
/// until independently checked against the visible Coins price for that gift.
class TikTokGiftCoinPriceCatalog implements GiftCoinPriceCatalog {
  TikTokGiftCoinPriceCatalog._({
    required this.region,
    required this.status,
    required this.source,
    required this.fetchedAtMs,
    required Map<int, VerifiedGiftCoinPrice> prices,
  }) : _prices = Map.unmodifiable(prices);

  static const int maxResponseBytes = _maxTikTokGiftCatalogResponseBytes;
  static const Duration defaultCacheTtl = Duration(hours: 24);
  static const Duration defaultRequestTimeout = Duration(seconds: 18);

  // The field mapping is corroborated by TikTok web-player implementation
  // notes and an independent catalogue of Indonesian viewer Coin prices.
  // This is not a direct capture of the user's own gift panel.
  static const String _indonesiaCoinPriceSemanticsEvidence =
      'https://reelshift.app/blog/tiktok-gift-values; '
      'https://beetgames.com/tiktok-gifts/id/';

  // This is the exact browser profile used by the successful Indonesian probe.
  static const Map<String, String> _browserParams = {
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
  };

  static const Map<String, String> _browserHeaders = {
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
  };

  final String region;
  final TikTokGiftCatalogStatus status;
  final TikTokGiftCatalogSource? source;
  final int? fetchedAtMs;
  final Map<int, VerifiedGiftCoinPrice> _prices;

  int get giftCount => _prices.length;

  @override
  VerifiedGiftCoinPrice? lookup(int giftId) => _prices[giftId];

  /// Reads a fresh local cache first, otherwise performs one global request.
  ///
  /// Cache entries expire after 24 hours. Expired entries are not used if the
  /// refresh fails, so an old catalogue cannot silently determine a gift tier.
  static Future<TikTokGiftCoinPriceCatalog> load({
    String region = 'ID',
    TikTokGiftCatalogFetcher? fetcher,
    Duration requestTimeout = defaultRequestTimeout,
    Duration cacheTtl = defaultCacheTtl,
    TikTokGiftCatalogCacheStore? cacheStore,
    int? nowMs,
  }) async {
    final cleanRegion = region.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(cleanRegion)) {
      throw ArgumentError.value(region, 'region', 'must be a two-letter code');
    }
    if (requestTimeout <= Duration.zero) {
      throw ArgumentError.value(
        requestTimeout,
        'requestTimeout',
        'must be greater than zero',
      );
    }
    if (cacheTtl <= Duration.zero) {
      throw ArgumentError.value(
        cacheTtl,
        'cacheTtl',
        'must be greater than zero',
      );
    }

    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    if (cacheStore != null) {
      try {
        final cached = await cacheStore.readTikTokGiftCatalogCache(cleanRegion);
        if (cached != null &&
            cached.fetchedAtMs <= now &&
            now - cached.fetchedAtMs < cacheTtl.inMilliseconds) {
          final parsedCache = _parseCachedPayload(cached.payloadJson);
          if (parsedCache != null && parsedCache.prices.isNotEmpty) {
            return _fromPrices(
              region: cleanRegion,
              parsed: parsedCache,
              source: TikTokGiftCatalogSource.cache,
              fetchedAtMs: cached.fetchedAtMs,
            );
          }
        }
      } on Object {
        // A cache read problem must not prevent a fresh network attempt.
      }
    }

    TikTokGiftCatalogHttpResponse response;
    try {
      response = await (fetcher ?? _fetchHttp)(
        buildGlobalCatalogUri(region: cleanRegion),
        _browserHeaders,
      ).timeout(requestTimeout);
    } on Object {
      return _empty(
        region: cleanRegion,
        status: TikTokGiftCatalogStatus.unavailable,
      );
    }

    final parsed = _parseResponse(response);
    if (parsed.status != TikTokGiftCatalogStatus.available ||
        parsed.prices.isEmpty) {
      return _empty(region: cleanRegion, status: parsed.status);
    }

    final fetchedAt = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    if (cacheStore != null) {
      try {
        await cacheStore.writeTikTokGiftCatalogCache(
          region: cleanRegion,
          payloadJson: _encodeCachePayload(parsed.prices),
          fetchedAtMs: fetchedAt,
        );
      } on Object {
        // Caching is best-effort; the current valid response can still be used.
      }
    }

    return _fromPrices(
      region: cleanRegion,
      parsed: parsed,
      source: TikTokGiftCatalogSource.global,
      fetchedAtMs: fetchedAt,
    );
  }

  static Uri buildGlobalCatalogUri({String region = 'ID'}) {
    final cleanRegion = region.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(cleanRegion)) {
      throw ArgumentError.value(region, 'region', 'must be a two-letter code');
    }
    final params = Map<String, String>.from(_browserParams)
      ..['priority_region'] = cleanRegion
      ..['region'] = cleanRegion;
    return Uri.https(
      'webcast.tiktok.com',
      '/webcast/gift/list/',
      params,
    );
  }

  static Future<TikTokGiftCatalogHttpResponse> _fetchHttp(
    Uri uri,
    Map<String, String> headers,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8)
      ..autoUncompress = true;
    try {
      return await _performHttpRequest(client, uri, headers)
          .timeout(defaultRequestTimeout);
    } on Object {
      return TikTokGiftCatalogHttpResponse(
        statusCode: 0,
        bodyBytes: const [],
      );
    } finally {
      client.close(force: true);
    }
  }

  static Future<TikTokGiftCatalogHttpResponse> _performHttpRequest(
    HttpClient client,
    Uri uri,
    Map<String, String> headers,
  ) async {
    final request = await client.getUrl(uri);
    for (final entry in headers.entries) {
      request.headers.set(entry.key, entry.value);
    }

    final response = await request.close();
    return TikTokGiftCatalogHttpResponse.fromStream(
      response.statusCode,
      response,
    );
  }

  static _ParsedCatalog _parseResponse(
    TikTokGiftCatalogHttpResponse response,
  ) {
    if (response.statusCode == 403 || response.statusCode == 429) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.rejected, {});
    }
    if (response.statusCode != 200) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.unavailable, {});
    }
    if (response.exceedsSizeLimit ||
        response.bodyBytes.length > maxResponseBytes) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }
    if (response.bodyBytes.isEmpty) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.empty, {});
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }
    if (decoded is! Map) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }

    final apiStatus = _asInt(decoded['status_code']);
    if (apiStatus == null) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }
    if (apiStatus != 0) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.rejected, {});
    }

    final data = decoded['data'];
    if (data is! Map) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }
    final gifts = data['gifts'];
    if (gifts is! List) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }
    if (gifts.isEmpty) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.empty, {});
    }

    final occurrences = <int, List<int?>>{};
    for (final raw in gifts) {
      if (raw is! Map) continue;
      final giftId = _asPositiveInt(raw['id'] ?? raw['giftId']);
      if (giftId == null) continue;
      final price = _asPositiveInt(
        raw['diamond_count'] ?? raw['diamondCount'],
      );
      occurrences.putIfAbsent(giftId, () => <int?>[]).add(price);
    }

    final prices = <int, int>{};
    for (final entry in occurrences.entries) {
      if (entry.value.length != 1) continue;
      final price = entry.value.single;
      if (price != null) prices[entry.key] = price;
    }
    if (prices.isEmpty) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }
    return _ParsedCatalog(TikTokGiftCatalogStatus.available, prices);
  }

  static _ParsedCatalog? _parseCachedPayload(String payloadJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(payloadJson);
    } on Object {
      return null;
    }
    if (decoded is! Map || _asInt(decoded['version']) != 1) return null;
    final rawPrices = decoded['prices'];
    if (rawPrices is! List) return null;

    final occurrences = <int, List<int?>>{};
    for (final raw in rawPrices) {
      if (raw is! Map) continue;
      final giftId = _asPositiveInt(raw['giftId']);
      if (giftId == null) continue;
      final price = _asPositiveInt(raw['coinPrice']);
      occurrences.putIfAbsent(giftId, () => <int?>[]).add(price);
    }

    final prices = <int, int>{};
    for (final entry in occurrences.entries) {
      if (entry.value.length != 1) continue;
      final price = entry.value.single;
      if (price != null) prices[entry.key] = price;
    }
    if (prices.isEmpty) return null;
    return _ParsedCatalog(TikTokGiftCatalogStatus.available, prices);
  }

  static String _encodeCachePayload(Map<int, int> prices) {
    final orderedIds = prices.keys.toList()..sort();
    return jsonEncode({
      'version': 1,
      'prices': [
        for (final giftId in orderedIds)
          {'giftId': giftId, 'coinPrice': prices[giftId]},
      ],
    });
  }

  static TikTokGiftCoinPriceCatalog _fromPrices({
    required String region,
    required _ParsedCatalog parsed,
    required TikTokGiftCatalogSource source,
    required int fetchedAtMs,
  }) {
    final uri = buildGlobalCatalogUri(region: region);
    final prices = <int, VerifiedGiftCoinPrice>{
      for (final entry in parsed.prices.entries)
        entry.key: VerifiedGiftCoinPrice(
          giftId: entry.key,
          coinPrice: entry.value,
          sourceDiamondCountPerUnit: entry.value,
          evidenceReference:
              uri.toString() + '#giftId=' + entry.key.toString(),
          panelPriceVerified: false,
          coinPriceSemanticsVerified: region == 'ID',
          coinPriceSemanticsEvidenceReference:
              region == 'ID' ? _indonesiaCoinPriceSemanticsEvidence : '',
        ),
    };
    return TikTokGiftCoinPriceCatalog._(
      region: region,
      status: TikTokGiftCatalogStatus.available,
      source: source,
      fetchedAtMs: fetchedAtMs,
      prices: prices,
    );
  }

  static TikTokGiftCoinPriceCatalog _empty({
    required String region,
    required TikTokGiftCatalogStatus status,
  }) {
    return TikTokGiftCoinPriceCatalog._(
      region: region,
      status: status,
      source: null,
      fetchedAtMs: null,
      prices: const {},
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static int? _asPositiveInt(Object? value) {
    final parsed = _asInt(value);
    return parsed != null && parsed > 0 ? parsed : null;
  }
}

class _ParsedCatalog {
  const _ParsedCatalog(this.status, this.prices);

  final TikTokGiftCatalogStatus status;
  final Map<int, int> prices;
}
