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

Future<void> main() async {
  var httpStatus = 0;
  var receivedBytes = 0;
  var exceedsSizeLimit = false;
  String? networkErrorType;

  final catalog = await TikTokGiftCoinPriceCatalog.load(
    roomId: '',
    region: 'ID',
    language: 'id-ID',
    requestTimeout: const Duration(seconds: 35),
    fetcher: (uri, headers) async {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);
      try {
        final request = await client.getUrl(uri).timeout(
              const Duration(seconds: 10),
            );
        for (final entry in headers.entries) {
          request.headers.set(entry.key, entry.value);
        }
        final response = await request.close().timeout(
              const Duration(seconds: 15),
            );
        httpStatus = response.statusCode;

        final body = BytesBuilder(copy: false);
        await for (final chunk in response.timeout(
          const Duration(seconds: 12),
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

  stdout.writeln('PROBE=TikTok regional gift catalogue');
  stdout.writeln('REQUEST_REGION=ID');
  stdout.writeln('REQUEST_LANGUAGE=id-ID');
  stdout.writeln('ROOM_ID=omitted');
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
    stderr.writeln('PROBE_RESULT=FAIL');
    exitCode = 2;
    return;
  }

  stdout.writeln('PROBE_RESULT=HTTP_AND_CATALOG_PARSE_OK');
}
