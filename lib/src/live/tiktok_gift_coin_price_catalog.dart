import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'print_job.dart';

enum TikTokGiftCatalogStatus {
  available,
  empty,
  rejected,
  malformed,
  unavailable,
}

enum TikTokGiftCatalogSource {
  room,
  region,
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
}

typedef TikTokGiftCatalogFetcher = Future<TikTokGiftCatalogHttpResponse>
    Function(Uri uri, Map<String, String> headers);

/// A local, in-memory price map loaded from TikTok's own gift-list endpoint.
///
/// The room request is attempted first. If TikTok returns an empty, invalid,
/// or unavailable response, the public region catalogue is tried without a
/// room ID, cookies, session credentials, proxy, or signing service.
///
/// TikTok calls the catalogue field diamond_count. The LIVE payload exposes
/// the corresponding per-unit value as diamondCount. The two values are
/// joined only for the same gift ID and only when the values match exactly.
/// Ambiguous duplicate IDs and entries without a positive value are omitted.
class TikTokGiftCoinPriceCatalog implements GiftCoinPriceCatalog {
  TikTokGiftCoinPriceCatalog._({
    required this.region,
    required this.status,
    required this.source,
    required Map<int, VerifiedGiftCoinPrice> prices,
  }) : _prices = Map.unmodifiable(prices);

  static const int _maxResponseBytes = 2 * 1024 * 1024;

  final String region;
  final TikTokGiftCatalogStatus status;
  final TikTokGiftCatalogSource? source;
  final Map<int, VerifiedGiftCoinPrice> _prices;

  int get giftCount => _prices.length;

  @override
  VerifiedGiftCoinPrice? lookup(int giftId) => _prices[giftId];

  /// Loads a room catalogue, then falls back to the country/region catalogue.
  ///
  /// This method makes at most two HTTPS requests. Supplying fetcher allows
  /// deterministic tests without making network requests.
  static Future<TikTokGiftCoinPriceCatalog> load({
    required String roomId,
    String region = 'ID',
    String language = 'id-ID',
    TikTokGiftCatalogFetcher? fetcher,
    Duration requestTimeout = const Duration(seconds: 12),
  }) async {
    final cleanRegion = region.trim().toUpperCase();
    final cleanLanguage = language.trim();
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(cleanRegion)) {
      throw ArgumentError.value(region, 'region', 'must be a two-letter code');
    }
    if (cleanLanguage.isEmpty) {
      throw ArgumentError.value(language, 'language', 'must not be empty');
    }

    final get = fetcher ?? _fetchHttp;
    final attempts = <_CatalogRequest>[];
    final cleanRoomId = roomId.trim();
    if (cleanRoomId.isNotEmpty) {
      attempts.add(
        _CatalogRequest(
          source: TikTokGiftCatalogSource.room,
          uri: buildRoomCatalogUri(cleanRoomId),
          headers: _roomHeaders,
        ),
      );
    }
    attempts.add(
      _CatalogRequest(
        source: TikTokGiftCatalogSource.region,
        uri: buildRegionCatalogUri(
          region: cleanRegion,
          language: cleanLanguage,
        ),
        headers: _regionHeaders,
      ),
    );

    var lastStatus = TikTokGiftCatalogStatus.unavailable;
    for (final request in attempts) {
      TikTokGiftCatalogHttpResponse response;
      try {
        response = await get(request.uri, request.headers)
            .timeout(requestTimeout);
      } on Object {
        lastStatus = TikTokGiftCatalogStatus.unavailable;
        continue;
      }

      final parsed = _parseResponse(response);
      lastStatus = parsed.status;
      if (parsed.status != TikTokGiftCatalogStatus.available) continue;

      final prices = <int, VerifiedGiftCoinPrice>{};
      for (final entry in parsed.prices.entries) {
        final price = entry.value;
        prices[entry.key] = VerifiedGiftCoinPrice(
          giftId: entry.key,
          coinPrice: price,
          sourceDiamondCountPerUnit: price,
          evidenceReference:
              request.uri.toString() + '#giftId=' + entry.key.toString(),
        );
      }
      if (prices.isNotEmpty) {
        return TikTokGiftCoinPriceCatalog._(
          region: cleanRegion,
          status: TikTokGiftCatalogStatus.available,
          source: request.source,
          prices: prices,
        );
      }
    }

    return TikTokGiftCoinPriceCatalog._(
      region: cleanRegion,
      status: lastStatus,
      source: null,
      prices: const {},
    );
  }

  static Uri buildRoomCatalogUri(String roomId) {
    final cleanRoomId = roomId.trim();
    if (cleanRoomId.isEmpty) {
      throw ArgumentError.value(roomId, 'roomId', 'must not be empty');
    }
    return Uri.https(
      'webcast.tiktok.com',
      '/webcast/gift/list/',
      {
        'aid': '1988',
        'app_name': 'tiktok_web',
        'device_platform': 'web_pc',
        'room_id': cleanRoomId,
        'language': 'en',
        'app_language': 'en',
      },
    );
  }

  /// Region fallback used by open-source TikTok LIVE clients when a room list
  /// is unavailable. It intentionally does not include room_id or credentials.
  static Uri buildRegionCatalogUri({
    required String region,
    required String language,
  }) {
    final cleanRegion = region.trim().toUpperCase();
    final cleanLanguage = language.trim();
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(cleanRegion)) {
      throw ArgumentError.value(region, 'region', 'must be a two-letter code');
    }
    if (cleanLanguage.isEmpty) {
      throw ArgumentError.value(language, 'language', 'must not be empty');
    }
    return Uri.https(
      'webcast.tiktok.com',
      '/webcast/gift/list/',
      {
        'aid': '1988',
        'app_language': cleanLanguage,
        'region': cleanRegion,
        'sys_region': cleanRegion,
      },
    );
  }

  static const Map<String, String> _roomHeaders = {
    'User-Agent': 'Mozilla/5.0',
    'Accept': 'application/json',
    'Referer': 'https://www.tiktok.com/',
  };

  static const Map<String, String> _regionHeaders = {
    'User-Agent': 'Mozilla/5.0',
    'Accept': 'application/json',
  };

  static Future<TikTokGiftCatalogHttpResponse> _fetchHttp(
    Uri uri,
    Map<String, String> headers,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.getUrl(uri).timeout(
            const Duration(seconds: 8),
          );
      for (final entry in headers.entries) {
        request.headers.set(entry.key, entry.value);
      }
      final response = await request.close().timeout(
            const Duration(seconds: 10),
          );
      final builder = BytesBuilder(copy: false);
      var receivedBytes = 0;
      await for (final chunk in response.timeout(
        const Duration(seconds: 10),
      )) {
        receivedBytes += chunk.length;
        if (receivedBytes > _maxResponseBytes) {
          return TikTokGiftCatalogHttpResponse(
            statusCode: response.statusCode,
            bodyBytes: const [],
            exceedsSizeLimit: true,
          );
        }
        builder.add(chunk);
      }
      return TikTokGiftCatalogHttpResponse(
        statusCode: response.statusCode,
        bodyBytes: builder.takeBytes(),
      );
    } on Object {
      return TikTokGiftCatalogHttpResponse(
        statusCode: 0,
        bodyBytes: const [],
      );
    } finally {
      client.close(force: true);
    }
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
        response.bodyBytes.length > _maxResponseBytes) {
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

    final apiStatus = _asInt(decoded['status_code'] ?? decoded['statusCode']);
    if (apiStatus != null && apiStatus != 0) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.rejected, {});
    }
    final data = decoded['data'];
    if (data is! Map) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }

    final gifts = _extractGiftList(data);
    if (gifts == null) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.malformed, {});
    }
    if (gifts.isEmpty) {
      return const _ParsedCatalog(TikTokGiftCatalogStatus.empty, {});
    }

    // Track every occurrence of an ID. Even repeated entries with the same
    // value are treated as ambiguous instead of silently selecting one.
    final occurrences = <int, List<int?>>{};
    for (final raw in gifts) {
      if (raw is! Map) continue;
      final giftId = _asPositiveInt(raw['id'] ?? raw['giftId']);
      if (giftId == null) continue;
      final coinPrice = _asPositiveInt(
        raw['diamond_count'] ?? raw['diamondCount'],
      );
      occurrences.putIfAbsent(giftId, () => <int?>[]).add(coinPrice);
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

  static List<dynamic>? _extractGiftList(Map data) {
    var sawEmptyList = false;
    for (final field in const ['gifts', 'gift_list', 'giftList']) {
      final value = data[field];
      if (value is List && value.isNotEmpty) return value;
      if (value is List) sawEmptyList = true;
    }

    final pages = data['pages'];
    if (pages is List) {
      final pageGifts = <dynamic>[];
      for (final page in pages) {
        if (page is! Map) continue;
        final value = page['gifts'];
        if (value is List) pageGifts.addAll(value);
      }
      if (pageGifts.isNotEmpty) return pageGifts;
      if (pages.isNotEmpty) sawEmptyList = true;
    }
    return sawEmptyList ? <dynamic>[] : null;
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

class _CatalogRequest {
  const _CatalogRequest({
    required this.source,
    required this.uri,
    required this.headers,
  });

  final TikTokGiftCatalogSource source;
  final Uri uri;
  final Map<String, String> headers;
}

class _ParsedCatalog {
  const _ParsedCatalog(this.status, this.prices);

  final TikTokGiftCatalogStatus status;
  final Map<int, int> prices;
}
