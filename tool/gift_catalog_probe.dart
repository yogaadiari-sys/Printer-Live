import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _maxResponseBytes = 8 * 1024 * 1024;
const _previousEventRawValues = <int, int>{
  17359: 149,
  10716: 1,
  1546655: 1,
};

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

int? _positiveInt(Object? value) {
  final parsed = value is int
      ? value
      : value is num && value.isFinite && value == value.roundToDouble()
          ? value.toInt()
          : value is String
              ? int.tryParse(value.trim())
              : null;
  return parsed != null && parsed > 0 ? parsed : null;
}

List<dynamic>? _giftsFrom(Object? decoded) {
  if (decoded is! Map) return null;
  final data = decoded['data'];
  if (data is! Map) return null;
  for (final key in const ['gifts', 'gift_list', 'giftList']) {
    final value = data[key];
    if (value is List) return value;
  }
  final pages = data['pages'];
  if (pages is List) {
    final result = <dynamic>[];
    for (final page in pages) {
      if (page is Map && page['gifts'] is List) {
        result.addAll(page['gifts'] as List);
      }
    }
    return result;
  }
  return null;
}

Future<void> main() async {
  var httpStatus = 0;
  var receivedBytes = 0;
  var declaredLength = -1;
  var exceedsSizeLimit = false;
  String? networkErrorType;
  Object? decoded;
  List<dynamic>? gifts;

  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8)
    ..autoUncompress = true;
  try {
    final uri = Uri.https(
      'webcast.tiktok.com',
      '/webcast/gift/list/',
      _browserParams,
    );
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
    declaredLength = response.contentLength;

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

    if (!exceedsSizeLimit && httpStatus == 200) {
      try {
        decoded = jsonDecode(utf8.decode(body.takeBytes()));
        gifts = _giftsFrom(decoded);
      } on FormatException {
        decoded = null;
      }
    }
  } on Object catch (error) {
    networkErrorType = error.runtimeType.toString();
  } finally {
    client.close(force: true);
  }

  stdout.writeln('PROBE=TikTok room-independent gift catalogue');
  stdout.writeln('REQUEST_PROFILE=TikTokLive-Python-v7-browser-defaults');
  stdout.writeln('REQUEST_REGION=ID');
  stdout.writeln('REQUEST_LANGUAGE=id');
  stdout.writeln('ROOM_ID=omitted');
  stdout.writeln('ACCOUNT_SESSION=omitted');
  stdout.writeln('SIGNING=omitted');
  stdout.writeln('BROWSER_PARAMETER_COUNT=${_browserParams.length}');
  stdout.writeln('HTTP_STATUS=$httpStatus');
  stdout.writeln('DECLARED_CONTENT_LENGTH=$declaredLength');
  stdout.writeln('RESPONSE_BYTES=$receivedBytes');
  stdout.writeln('RESPONSE_SIZE_LIMIT_EXCEEDED=$exceedsSizeLimit');
  if (networkErrorType != null) {
    stdout.writeln('NETWORK_ERROR_TYPE=$networkErrorType');
  }

  if (decoded is Map) {
    stdout.writeln('JSON_VALID=true');
    stdout.writeln('API_STATUS_CODE=${decoded['status_code'] ?? decoded['statusCode'] ?? 'missing'}');
    stdout.writeln('TOP_LEVEL_KEYS=${(decoded.keys.toList()..sort()).join(',')}');
    final data = decoded['data'];
    if (data is Map) {
      stdout.writeln('DATA_KEYS=${(data.keys.toList()..sort()).join(',')}');
    }
  } else {
    stdout.writeln('JSON_VALID=false');
  }

  if (gifts == null) {
    stdout.writeln('GIFT_LIST_PATH=not_found');
    stdout.writeln('GIFT_ROWS=0');
    stderr.writeln('PROBE_RESULT=CATALOG_UNAVAILABLE_OR_UNKNOWN_SCHEMA');
    exitCode = 2;
    return;
  }

  final occurrences = <int, List<Map>>{};
  for (final item in gifts) {
    if (item is! Map) continue;
    final id = _positiveInt(item['id'] ?? item['giftId']);
    if (id == null) continue;
    occurrences.putIfAbsent(id, () => <Map>[]).add(item);
  }

  final uniqueUsable = <int, int>{};
  var duplicateIds = 0;
  for (final entry in occurrences.entries) {
    if (entry.value.length != 1) {
      duplicateIds++;
      continue;
    }
    final price = _positiveInt(
      entry.value.single['diamond_count'] ??
          entry.value.single['diamondCount'],
    );
    if (price != null) uniqueUsable[entry.key] = price;
  }

  stdout.writeln('GIFT_ROWS=${gifts.length}');
  stdout.writeln('GIFT_IDS_WITH_SINGLE_POSITIVE_PRICE=${uniqueUsable.length}');
  stdout.writeln('DUPLICATE_GIFT_IDS=$duplicateIds');

  var samplesFound = 0;
  var samplesMatched = 0;
  for (final entry in _previousEventRawValues.entries) {
    final rows = occurrences[entry.key] ?? const <Map>[];
    final price = uniqueUsable[entry.key];
    final name = rows.length == 1
        ? (rows.single['name'] ?? rows.single['giftName'] ?? 'unknown')
        : rows.isEmpty
            ? 'not_found'
            : 'ambiguous';
    final matches = price != null && price == entry.value;
    if (price != null) samplesFound++;
    if (matches) samplesMatched++;
    stdout.writeln(
      'GIFT_ID=${entry.key} '
      'GIFT_NAME=$name '
      'PREVIOUS_LIVE_RAW=${entry.value} '
      'CATALOG_DIAMOND_COUNT=${price ?? 'not_found'} '
      'VALUE_MATCH=$matches',
    );
  }

  stdout.writeln('SAMPLE_IDS_FOUND=$samplesFound');
  stdout.writeln('SAMPLE_VALUES_MATCHED=$samplesMatched');
  if (uniqueUsable.isEmpty) {
    stderr.writeln('PROBE_RESULT=NO_USABLE_GIFT_ROWS');
    exitCode = 2;
    return;
  }
  stdout.writeln('PROBE_RESULT=CATALOG_AVAILABLE');
}
