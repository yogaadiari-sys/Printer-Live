import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:pfp_printer/pfp_printer.dart';

const _maxResponseBytes = 2 * 1024 * 1024;
const _previousEventRawValues = <int, int>{
  17359: 149,
  10716: 1,
  1546655: 1,
};

// Request profile modeled on TikTokLive Python v7's unsigned, room-independent
// fetch_gift_list(): full browser params/headers plus the non-account IDC cookie.
const _browserParams = <String, String>{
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

const _browserHeaders = <String, String>{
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
};

Future<void> main() async {
  var httpStatus = 0;
  var receivedBytes = 0;
  var exceedsSizeLimit = false;
  String? networkErrorType;

  final catalog = await TikTokGiftCoinPriceCatalog.load(
    roomId: '',
    region: 'ID',
    language: 'id',
    requestTimeout: const Duration(seconds: 35),
    fetcher: (initialUri, _) async {
      final uri = initialUri.replace(queryParameters: _browserParams);
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8)
        ..autoUncompress = true;
      try {
        final request = await client.getUrl(uri).timeout(
              const Duration(seconds: 10),
            );
        for (final entry in _browserHeaders.entries) {
          request.headers.set(entry.key, entry.value);
        }
        request.headers.set(
          HttpHeaders.cookieHeader,
          'tt-target-idc=useast1a',
        );
        final response = await request.close().timeout(
              const Duration(seconds: 15),
            );
        httpStatus = response.statusCode;

        final body = BytesBuilder(copy: false);
        await for (final chunk in response.timeout(
          const Duration(seconds: 15),
        )) {
          receivedBytes += chunk.length;
          if (receivedBytes > _maxResponseBytes) {
            exceedsSizeLimit = true;
            break;
          }
          body.add(chunk);
        }

        return TikTokGiftCatalogHttpResponse(
          statusCode: response.statusCode,
          bodyBytes: exceedsSizeLimit ? const [] : body.takeBytes(),
          exceedsSizeLimit: exceedsSizeLimit,
        );
      } on Object catch (error) {
        networkErrorType = error.runtimeType.toString();
        return TikTokGiftCatalogHttpResponse(
          statusCode: 0,
          bodyBytes: const [],
        );
      } finally {
        client.close(force: true);
      }
    },
  );

  stdout.writeln('PROBE=TikTok room-independent gift catalogue');
  stdout.writeln('REQUEST_PROFILE=TikTokLive-Python-v7-browser-defaults');
  stdout.writeln('REQUEST_REGION=ID');
  stdout.writeln('REQUEST_LANGUAGE=id');
  stdout.writeln('ROOM_ID=omitted');
  stdout.writeln('ACCOUNT_SESSION=omitted');
  stdout.writeln('BROWSER_PARAMETER_COUNT=${_browserParams.length}');
  stdout.writeln('SIGNING=omitted');
  stdout.writeln('HTTP_STATUS=$httpStatus');
  stdout.writeln('RESPONSE_BYTES=$receivedBytes');
  stdout.writeln('RESPONSE_SIZE_LIMIT_EXCEEDED=$exceedsSizeLimit');
  if (networkErrorType != null) {
    stdout.writeln('NETWORK_ERROR_TYPE=$networkErrorType');
  }
  stdout.writeln('CATALOG_STATUS=${catalog.status.name}');
  stdout.writeln('CATALOG_SOURCE=${catalog.source?.name ?? 'none'}');
  stdout.writeln('UNIQUE_GIFT_PRICE_COUNT=${catalog.giftCount}');

  var samplesFound = 0;
  var samplesMatched = 0;
  for (final entry in _previousEventRawValues.entries) {
    final price = catalog.lookup(entry.key);
    final valueMatches = price != null &&
        price.coinPrice == entry.value &&
        price.sourceDiamondCountPerUnit == entry.value;
    if (price != null) samplesFound++;
    if (valueMatches) samplesMatched++;

    stdout.writeln(
      'GIFT_ID=${entry.key} '
      'PREVIOUS_LIVE_RAW=${entry.value} '
      'CATALOG_DIAMOND_COUNT=${price?.coinPrice ?? 'not_found'} '
      'VALUE_MATCH=$valueMatches',
    );
  }
  stdout.writeln('SAMPLE_IDS_FOUND=$samplesFound');
  stdout.writeln('SAMPLE_VALUES_MATCHED=$samplesMatched');

  if (catalog.status != TikTokGiftCatalogStatus.available ||
      catalog.giftCount == 0) {
    stderr.writeln('PROBE_RESULT=CATALOG_UNAVAILABLE');
    exitCode = 2;
    return;
  }

  stdout.writeln('PROBE_RESULT=CATALOG_AVAILABLE');
}
