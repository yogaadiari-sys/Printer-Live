import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';

import '../../tool/live_observer.dart';

void main() {
  test('public catalog request uses the unsigned endpoint without credentials',
      () {
    final request = buildPublicGiftCatalogRequest(' room-123 ');

    expect(request.uri.scheme, 'https');
    expect(request.uri.host, 'webcast.tiktok.com');
    expect(request.uri.path, '/webcast/gift/list/');
    expect(request.uri.queryParameters, {
      'aid': '1988',
      'app_name': 'tiktok_web',
      'device_platform': 'web_pc',
      'room_id': 'room-123',
      'language': 'en',
      'app_language': 'en',
    });
    expect(request.headers['User-Agent'], 'Mozilla/5.0');
    expect(request.headers['Accept'], 'application/json');
    expect(request.headers['Referer'], 'https://www.tiktok.com/');
    final headerNames = request.headers.keys.map((key) => key.toLowerCase());
    expect(headerNames, isNot(contains('cookie')));
    expect(headerNames, isNot(contains('authorization')));
    expect(
      () => buildPublicGiftCatalogRequest('  '),
      throwsArgumentError,
    );
  });

  test('HTTP 200 HTML challenge is identified without exposing its content',
      () {
    const privateMarker = 'PRIVATE_RESPONSE_MARKER';
    final htmlBody = '<!doctype html><title>' + privateMarker + '</title>';
    final result = parsePublicGiftCatalogResponse(
      httpStatusCode: 200,
      headers: {
        'content-type': 'text/html; charset=utf-8',
        'content-length': utf8.encode(htmlBody).length.toString(),
      },
      bodyBytes: Uint8List.fromList(utf8.encode(htmlBody)),
    );

    expect(result.status, GiftCatalogStatus.malformed);
    expect(result.diagnostic.httpStatusCode, 200);
    expect(result.diagnostic.contentType, 'text/html');
    expect(result.diagnostic.bodyFormat, 'html');
    expect(result.diagnostic.issue, 'invalid_json');
    expect(result.diagnostic.toSafeSummary(), isNot(contains(privateMarker)));
  });

  test('valid catalog records response metadata and schema, not gift values',
      () {
    const privateName = 'PRIVATE_GIFT_NAME';
    final body = jsonEncode({
      'status_code': 0,
      'data': {
        'gifts': [
          {'id': 5655, 'name': privateName, 'diamond_count': 1},
          {'id': 5655, 'name': 'Variant', 'diamond_count': 2},
          {'id': 7934, 'name': 'Heart Me', 'diamond_count': 1},
        ],
      },
    });
    final result = parsePublicGiftCatalogResponse(
      httpStatusCode: 200,
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'Content-Length': utf8.encode(body).length.toString(),
        'Content-Encoding': 'identity',
      },
      bodyBytes: Uint8List.fromList(utf8.encode(body)),
    );

    expect(result.status, GiftCatalogStatus.available);
    expect(result.items[5655], hasLength(2));
    expect(result.items[7934], hasLength(1));
    expect(result.diagnostic.contentType, 'application/json');
    expect(result.diagnostic.contentEncoding, 'identity');
    expect(result.diagnostic.rootKeys, ['data', 'status_code']);
    expect(result.diagnostic.dataKeys, ['gifts']);
    expect(result.diagnostic.giftsField, 'gifts');
    expect(result.diagnostic.giftsType, 'array');
    expect(result.diagnostic.giftEntryCount, 3);
    expect(result.diagnostic.validGiftEntryCount, 3);
    expect(result.diagnostic.toSafeSummary(), isNot(contains(privateName)));
  });

  test('JSON schema mismatch is malformed, not a successful empty catalog',
      () {
    final missingField = GiftCatalogResult.parse(
      '{"status_code":0,"data":{"gift_info":[]}}',
    );
    final wrongType = GiftCatalogResult.parse(
      '{"status_code":0,"data":{"gifts":{"id":1}}}',
    );
    final invalidEntries = GiftCatalogResult.parse(
      '{"status_code":0,"data":{"gifts":[{"name":"No ID"}]}}',
    );
    final validEmpty = GiftCatalogResult.parse(
      '{"status_code":0,"data":{"gifts":[]}}',
    );

    expect(missingField.status, GiftCatalogStatus.malformed);
    expect(missingField.diagnostic.issue, 'missing_gifts_field');
    expect(wrongType.status, GiftCatalogStatus.malformed);
    expect(wrongType.diagnostic.issue, 'gifts_not_array');
    expect(invalidEntries.status, GiftCatalogStatus.malformed);
    expect(invalidEntries.diagnostic.issue, 'no_valid_gift_entries');
    expect(validEmpty.status, GiftCatalogStatus.empty);
  });

  test('anti-XSSI response prefix is detected without silently rewriting data',
      () {
    final result = GiftCatalogResult.parse(
      ")]}',\n{\"status_code\":0,\"data\":{\"gifts\":[]}}",
    );

    expect(result.status, GiftCatalogStatus.malformed);
    expect(result.diagnostic.bodyFormat, 'anti_xssi_candidate');
    expect(result.diagnostic.issue, 'invalid_json');
  });

  test('HTTP rejection and server failure remain distinguishable', () {
    final forbidden = parsePublicGiftCatalogResponse(
      httpStatusCode: 403,
      headers: const {'content-type': 'text/html'},
      bodyBytes: Uint8List(0),
    );
    final rateLimited = parsePublicGiftCatalogResponse(
      httpStatusCode: 429,
      headers: const {'content-type': 'application/json'},
      bodyBytes: Uint8List(0),
    );
    final serverError = parsePublicGiftCatalogResponse(
      httpStatusCode: 503,
      headers: const {'content-type': 'text/plain'},
      bodyBytes: Uint8List(0),
    );

    expect(forbidden.status, GiftCatalogStatus.rejected);
    expect(forbidden.diagnostic.issue, 'http_status');
    expect(forbidden.diagnostic.httpStatusCode, 403);
    expect(rateLimited.status, GiftCatalogStatus.rejected);
    expect(serverError.status, GiftCatalogStatus.unavailable);
    expect(serverError.diagnostic.httpStatusCode, 503);
  });

  test('invalid UTF-8 and oversized response are reported safely', () {
    final invalidUtf8 = parsePublicGiftCatalogResponse(
      httpStatusCode: 200,
      headers: const {'content-type': 'application/json'},
      bodyBytes: Uint8List.fromList([0xff, 0xfe, 0xfa]),
    );
    final tooLarge = parsePublicGiftCatalogResponse(
      httpStatusCode: 200,
      headers: const {'content-type': 'application/json'},
      bodyBytes: Uint8List(_maxCatalogBytesForTest),
    );

    expect(invalidUtf8.status, GiftCatalogStatus.malformed);
    expect(invalidUtf8.diagnostic.issue, 'invalid_utf8');
    expect(invalidUtf8.diagnostic.bodyFormat, 'text_or_unknown');
    expect(tooLarge.status, GiftCatalogStatus.malformed);
    expect(
      tooLarge.diagnostic.issue,
      'response_exceeds_size_limit',
    );
  });
}

const int _maxCatalogBytesForTest = 2 * 1024 * 1024 + 1;
