import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pfp_printer/pfp_printer.dart';
import 'package:piratetok_live/piratetok_live.dart';

const _maxTracked = 10000;
const _maxDetailLines = 500;
const _maxCatalogBytes = 2 * 1024 * 1024;

class SessionFingerprinter {
  SessionFingerprinter(List<int> secret) : _hmac = Hmac(sha256, secret);

  factory SessionFingerprinter.random() {
    final random = Random.secure();
    return SessionFingerprinter(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
  }

  final Hmac _hmac;

  String tag(String namespace, String value) => _hmac
      .convert(utf8.encode('$namespace:$value'))
      .toString()
      .substring(0, 16);
}

enum GiftCatalogStatus { available, empty, rejected, malformed, unavailable }

class GiftCatalogItem {
  const GiftCatalogItem({
    required this.giftId,
    required this.name,
    required this.diamondCount,
  });

  final int giftId;
  final String name;
  final int? diamondCount;
}

class GiftCatalogResult {
  GiftCatalogResult({
    required this.status,
    Map<int, List<GiftCatalogItem>> items = const {},
  }) : items = Map.unmodifiable({
          for (final entry in items.entries)
            entry.key: List<GiftCatalogItem>.unmodifiable(entry.value),
        });

  final GiftCatalogStatus status;
  final Map<int, List<GiftCatalogItem>> items;

  factory GiftCatalogResult.parse(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      return GiftCatalogResult(status: GiftCatalogStatus.malformed);
    }
    if (decoded is! Map) {
      return GiftCatalogResult(status: GiftCatalogStatus.malformed);
    }
    final statusCode = _asInt(decoded['status_code'] ?? decoded['statusCode']);
    if (statusCode != null && statusCode != 0) {
      return GiftCatalogResult(status: GiftCatalogStatus.rejected);
    }
    final data = decoded['data'];
    if (data is! Map) {
      return GiftCatalogResult(status: GiftCatalogStatus.malformed);
    }
    final rawGifts = data['gifts'] ?? data['gift_list'] ?? data['giftList'];
    if (rawGifts is! List) {
      return GiftCatalogResult(status: GiftCatalogStatus.empty);
    }

    final items = <int, List<GiftCatalogItem>>{};
    for (final raw in rawGifts) {
      if (raw is! Map) continue;
      final giftId = _asInt(raw['id'] ?? raw['giftId']);
      if (giftId == null || giftId <= 0) continue;
      final name = raw['name'] ?? raw['giftName'];
      final diamondCount = _asInt(
        raw['diamond_count'] ?? raw['diamondCount'],
      );
      items.putIfAbsent(giftId, () => <GiftCatalogItem>[]).add(
            GiftCatalogItem(
              giftId: giftId,
              name: name is String ? _safeName(name) : '',
              diamondCount: diamondCount,
            ),
          );
    }
    return GiftCatalogResult(
      status:
          items.isEmpty ? GiftCatalogStatus.empty : GiftCatalogStatus.available,
      items: items,
    );
  }
}

class _SeenGift {
  _SeenGift(this.name);

  final String name;
  final Set<int> sourceDiamondCounts = <int>{};
}

class _ComboState {
  _ComboState({
    required this.lastCount,
    required this.isFinal,
    this.finalMessageTag,
  });

  int lastCount;
  bool isFinal;
  String? finalMessageTag;
}

class LiveSessionObserver {
  LiveSessionObserver({
    required this.fingerprinter,
    required this.write,
  });

  final SessionFingerprinter fingerprinter;
  final void Function(String line) write;

  final Map<String, Set<String>> _identifierTags = {};
  final Map<String, int> _identifierPresence = {};
  final Map<String, int> _identifierRepeats = {};
  final Map<String, String> _messageShapes = {};
  final Map<String, _ComboState> _combos = {};
  final Map<int, _SeenGift> _seenGifts = {};
  final Map<String, int> _comboStats = {};
  final Map<String, int> activityCounts = {
    for (final kind in LiveActivityKind.values) kind.name: 0,
  };

  static const _idFields = [
    'commonMsgId',
    'commonLogId',
    'giftLogId',
    'orderId',
    'responseMessageMsgId',
    'pushFrameLogId',
    'senderUserId',
    'senderUsername',
    'groupId',
  ];

  int giftEvents = 0;
  int comboEvents = 0;
  int sameMessageSameShape = 0;
  int sameMessageDifferentShape = 0;
  int messageLimitHits = 0;
  int comboLimitHits = 0;
  int detailLines = 0;
  int likeCountSum = 0;
  int? latestLikeTotal;
  int commentsWithText = 0;
  int commentsWithoutText = 0;

  void observeGift(NormalizedGiftEvent event) {
    giftEvents++;
    final identifiers = <String, String?>{
      'commonMsgId': event.commonMsgId,
      'commonLogId': event.commonLogId,
      'giftLogId': event.giftLogId,
      'orderId': event.orderId,
      'responseMessageMsgId': event.responseMessageMsgId,
      'pushFrameLogId': event.pushFrameLogId,
      'senderUserId': event.senderUserId,
      'senderUsername': event.senderUsername,
      'groupId': event.groupId?.toString(),
    };
    final tags = <String, String?>{};
    for (final field in _idFields) {
      final tag = _tag(field, identifiers[field]);
      tags[field] = tag;
      _recordIdentifier(field, tag);
    }

    final roomTag = fingerprinter.tag('roomId', event.roomId);
    final messageTag = tags['commonMsgId'];
    final senderTag = tags['senderUserId'];
    final groupTag = tags['groupId'];
    _recordMessageShape(
      messageTag,
      roomTag: roomTag,
      event: event,
      senderTag: senderTag,
      groupTag: groupTag,
    );

    final name = _safeName(event.giftName);
    final gift = _seenGifts.putIfAbsent(event.giftId, () => _SeenGift(name));
    if (event.diamondCountPerUnit != null) {
      gift.sourceDiamondCounts.add(event.diamondCountPerUnit!);
    }
    if (event.isCombo) comboEvents++;
    final comboText = event.isCombo
        ? _observeCombo(
            event,
            roomTag: roomTag,
            senderTag: senderTag,
            groupTag: groupTag,
            messageTag: messageTag,
          )
        : 'non-combo';

    if (detailLines < _maxDetailLines) {
      detailLines++;
      final idLine = _idFields
          .map((field) => '$field=${tags[field] ?? 'tidak-ada'}')
          .join(' ');
      write(
        '[GIFT] name=$name giftId=${event.giftId} '
        'type=${event.giftType} repeatCount=${event.repeatCount} '
        'repeatEnd=${event.repeatEnd} '
        'senderHash=${senderTag ?? 'tidak-ada'} '
        'groupHash=${groupTag ?? 'tidak-ada'} '
        'msgHash=${messageTag ?? 'tidak-ada'} '
        'combo=$comboText '
        'diamondCountMentah=${event.diamondCountPerUnit ?? 'tidak-ada'} '
        '(bukan otomatis Coins) ID:$idLine',
      );
    } else if (detailLines == _maxDetailLines) {
      detailLines++;
      write('Detail gift dibatasi; ringkasan akhir tetap menghitung event.');
    }
  }

  void observeActivity(NormalizedLiveActivityEvent event) {
    activityCounts[event.kind.name] =
        (activityCounts[event.kind.name] ?? 0) + 1;
    if (event.kind == LiveActivityKind.like) {
      likeCountSum += event.likeCount ?? 0;
      latestLikeTotal = event.likeTotal ?? latestLikeTotal;
    }
    if (event.kind == LiveActivityKind.comment) {
      if (event.hasContent) {
        commentsWithText++;
      } else {
        commentsWithoutText++;
      }
    }
    if (detailLines >= _maxDetailLines) return;
    detailLines++;
    if (event.kind == LiveActivityKind.comment) {
      write(
        '[FREE] comment diterima; isi disembunyikan; '
        'actorId=${event.hasActor ? 'ada' : 'tidak-ada'}; '
        'teks=${event.hasContent ? 'ada' : 'kosong'}',
      );
    } else if (event.kind == LiveActivityKind.like) {
      write(
        '[FREE] like diterima; count=${event.likeCount ?? 'tidak-ada'}; '
        'total=${event.likeTotal ?? 'tidak-ada'}; '
        'actorId=${event.hasActor ? 'ada' : 'tidak-ada'}',
      );
    } else {
      write(
        '[FREE] ${event.kind.name} diterima; '
        'actorId=${event.hasActor ? 'ada' : 'tidak-ada'}; '
        'responseMsgId='
        '${_isPresent(event.responseMessageMsgId) ? 'ada' : 'tidak'}; '
        'pushFrameLogId=${_isPresent(event.pushFrameLogId) ? 'ada' : 'tidak'}',
      );
    }
  }

  void writeSummary({required GiftCatalogResult catalog}) {
    write('');
    write('=== RINGKASAN PENGAMATAN LIVE ===');
    write('Gift diterima: $giftEvents');
    write('commonMsgIdVerified: false (tetap tidak aktif)');
    for (final field in _idFields) {
      final count = _identifierPresence[field] ?? 0;
      final unique = _identifierTags[field]?.length ?? 0;
      final repeats = _identifierRepeats[field] ?? 0;
      write(
        '$field: tersedia $count/$giftEvents; '
        'sidik unik=$unique; kemunculan ulang=$repeats',
      );
    }
    final missingCommonMsgId =
        giftEvents - (_identifierPresence['commonMsgId'] ?? 0);
    write('commonMsgId hilang: $missingCommonMsgId');
    write(
      'commonMsgId berulang dengan bentuk sama=$sameMessageSameShape; '
      'berulang dengan bentuk berbeda=$sameMessageDifferentShape.',
    );
    if (sameMessageSameShape + sameMessageDifferentShape == 0) {
      write('Retransmisi belum teramati; tidak dapat disimpulkan.');
    } else {
      write('Fingerprint berulang bukan bukti pasti retransmisi jaringan.');
    }
    write(
      'Combo: event=$comboEvents, pertama-terlihat=${_stat('firstSeen')}, '
      'pembaruan=${_stat('update')}, final=${_stat('final')}, '
      'payload-tidak-valid=${_stat('invalid')}, '
      'count-turun=${_stat('regressed')}, '
      'kandidat-groupId-reuse=${_stat('reuseCandidate')}, '
      'ID-final-sama-muncul-lagi=${_stat('sameFinalMessage')}.',
    );
    if (comboEvents == 0) {
      write(
        'Combo belum teramati; awal/pembaruan/final/groupId reuse '
        'tidak dapat disimpulkan.',
      );
    }
    if (_stat('reuseCandidate') == 0 && comboEvents > 0) {
      write('GroupId reuse belum terbukti maupun tersangkal dalam sesi ini.');
    }
    write('Free Event: $activityCounts');
    write('Like count yang dilaporkan: $likeCountSum (bukan Like unik)');
    write('Total Like terakhir: ${latestLikeTotal ?? 'belum ada'}');
    write(
      'Komentar: ${activityCounts['comment']}; '
      'isi ada=$commentsWithText; isi kosong=$commentsWithoutText; '
      'teks tidak disimpan.',
    );
    if (messageLimitHits > 0 || comboLimitHits > 0) {
      write(
        'Batas tracking tercapai: pesan=$messageLimitHits, '
        'combo=$comboLimitHits.',
      );
    }
    _writeCatalog(catalog);
    write(
      'Tidak ada payload mentah, ID penonton, atau isi komentar '
      'yang disimpan.',
    );
    write('Tidak ada PrintJob, antrean, SQLite, atau auto-print.');
  }

  void _writeCatalog(GiftCatalogResult catalog) {
    write('Katalog publik unsigned: ${catalog.status.name}.');
    for (final entry in _seenGifts.entries) {
      final matches = catalog.items[entry.key] ?? const <GiftCatalogItem>[];
      if (matches.isEmpty) {
        write(
          'giftId=${entry.key}: tidak ditemukan/tidak dapat dicocokkan '
          'di katalog.',
        );
        continue;
      }
      if (matches.length != 1) {
        write(
          'giftId=${entry.key}: katalog memiliki entri ganda; '
          'pencocokan ambigu.',
        );
        continue;
      }
      final item = matches.single;
      final sources = entry.value.sourceDiamondCounts;
      final comparison = item.diamondCount == null || sources.isEmpty
          ? 'tidak dapat dibandingkan'
          : sources.length == 1 && sources.single == item.diamondCount
              ? 'field sama'
              : 'field berbeda/bervariasi';
      write(
        'giftId=${entry.key}: eventName="${entry.value.name}", '
        'catalogName="${_safeName(item.name)}", '
        'nilai event=$sources, nilai katalog=${item.diamondCount}, '
        'perbandingan=$comparison.',
      );
    }
    write(
      'Harga Coins BELUM TERVERIFIKASI. Kecocokan giftId/diamond_count '
      'bukan bukti bahwa nilainya sama dengan harga Coins panel TikTok.',
    );
  }

  String? _tag(String namespace, String? raw) {
    if (!_isPresent(raw)) return null;
    return fingerprinter.tag(namespace, raw!.trim());
  }

  void _recordIdentifier(String field, String? tag) {
    if (tag == null) return;
    _identifierPresence[field] = (_identifierPresence[field] ?? 0) + 1;
    final seen = _identifierTags.putIfAbsent(field, () => <String>{});
    if (seen.contains(tag)) {
      _identifierRepeats[field] = (_identifierRepeats[field] ?? 0) + 1;
    } else if (seen.length < _maxTracked) {
      seen.add(tag);
    }
  }

  void _recordMessageShape(
    String? messageTag, {
    required String roomTag,
    required NormalizedGiftEvent event,
    required String? senderTag,
    required String? groupTag,
  }) {
    if (messageTag == null) return;
    final key = fingerprinter.tag('message-scope', '$roomTag:$messageTag');
    final shape = fingerprinter.tag(
      'gift-shape',
      jsonEncode([
        event.giftId,
        event.giftType,
        event.repeatCount,
        event.repeatEnd,
        senderTag,
        groupTag,
        event.diamondCountPerUnit,
      ]),
    );
    final previous = _messageShapes[key];
    if (previous != null) {
      if (previous == shape) {
        sameMessageSameShape++;
      } else {
        sameMessageDifferentShape++;
      }
    } else if (_messageShapes.length < _maxTracked) {
      _messageShapes[key] = shape;
    } else {
      messageLimitHits++;
    }
  }

  String _observeCombo(
    NormalizedGiftEvent event, {
    required String roomTag,
    required String? senderTag,
    required String? groupTag,
    required String? messageTag,
  }) {
    if (event.groupId == null ||
        event.groupId! <= 0 ||
        senderTag == null ||
        event.repeatCount <= 0 ||
        (event.repeatEnd != 0 && event.repeatEnd != 1)) {
      _inc('invalid');
      return 'payload-tidak-valid';
    }
    final key = fingerprinter.tag(
      'combo-scope',
      '$roomTag:$senderTag:${event.giftId}:$groupTag',
    );
    final previous = _combos[key];
    if (previous == null) {
      if (_combos.length >= _maxTracked) {
        comboLimitHits++;
        return 'batas-tracking-tercapai';
      }
      final isFinal = event.repeatEnd == 1;
      _combos[key] = _ComboState(
        lastCount: event.repeatCount,
        isFinal: isFinal,
        finalMessageTag: isFinal ? messageTag : null,
      );
      _inc('firstSeen');
      if (isFinal) _inc('final');
      return isFinal
          ? 'pertama-terlihat-sudah-final; awal-belum-teramati'
          : 'pertama-terlihat-pada-hitungan-${event.repeatCount}';
    }
    if (previous.isFinal) {
      if (messageTag != null && previous.finalMessageTag == messageTag) {
        _inc('sameFinalMessage');
        return 'ID-final-sama-muncul-lagi';
      }
      _inc('reuseCandidate');
      if (messageTag != null &&
          event.repeatCount == 1 &&
          event.repeatEnd == 0) {
        _combos[key] = _ComboState(
          lastCount: 1,
          isFinal: false,
        );
        return 'kandidat-groupId-reuse; streak-baru-terpantau; belum-terbukti';
      }
      return 'kandidat-groupId-reuse; belum-terbukti';
    }
    if (event.repeatCount < previous.lastCount) {
      _inc('regressed');
      return 'count-turun; state-pengamatan-dipertahankan';
    }
    final delta = event.repeatCount - previous.lastCount;
    previous.lastCount = event.repeatCount;
    _inc('update');
    if (event.repeatEnd == 1) {
      previous.isFinal = true;
      previous.finalMessageTag = messageTag;
      _inc('final');
    }
    return 'pembaruan-delta-$delta${event.repeatEnd == 1 ? '-final' : ''}';
  }

  int _stat(String key) => _comboStats[key] ?? 0;

  void _inc(String key) {
    _comboStats[key] = (_comboStats[key] ?? 0) + 1;
  }
}

Future<GiftCatalogResult> fetchPublicGiftCatalog(String roomId) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final uri = Uri.https(
      'webcast.tiktok.com',
      '/webcast/gift/list/',
      {
        'aid': '1988',
        'app_name': 'tiktok_web',
        'device_platform': 'web_pc',
        'room_id': roomId,
        'language': 'en',
        'app_language': 'en',
      },
    );
    final request = await client.getUrl(uri);
    request.headers.set(HttpHeaders.userAgentHeader, 'Mozilla/5.0');
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set(HttpHeaders.refererHeader, 'https://www.tiktok.com/');
    // Intentionally no cookie, session, authorization, signer, or proxy.
    final response = await request.close().timeout(const Duration(seconds: 10));
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      return GiftCatalogResult(status: GiftCatalogStatus.unavailable);
    }
    final builder = await response.fold<BytesBuilder>(
      BytesBuilder(copy: false),
      (current, chunk) {
        if (current.length + chunk.length > _maxCatalogBytes) {
          throw const FormatException('catalog response exceeds safety limit');
        }
        current.add(chunk);
        return current;
      },
    ).timeout(const Duration(seconds: 10));
    return GiftCatalogResult.parse(utf8.decode(builder.takeBytes()));
  } on Object {
    return GiftCatalogResult(status: GiftCatalogStatus.unavailable);
  } finally {
    client.close(force: true);
  }
}

Future<int> runProbe({
  required String username,
  required Duration duration,
  void Function(String line)? write,
}) async {
  final output = write ?? (line) => stdout.writeln(line);
  final cleanUsername = username.trim().replaceFirst(RegExp(r'^@'), '');
  if (!RegExp(r'^[A-Za-z0-9._]{1,24}$').hasMatch(cleanUsername)) {
    output('Username tidak valid. Masukkan username publik, bukan URL.');
    return 2;
  }
  if (duration != const Duration(minutes: 3) &&
      duration != const Duration(minutes: 5) &&
      duration != const Duration(minutes: 8)) {
    output('Durasi harus 3, 5, atau 8 menit.');
    return 2;
  }

  output('PFP Printer — pengamat TikTok LIVE mandiri (tanpa APK)');
  output('Durasi setelah handshake: ${duration.inMinutes} menit.');
  output('Tidak ada password/cookie/session login pribadi.');
  output('Isi komentar, nama/ID penonton, dan payload mentah tidak dicetak.');
  output('Produksi: tidak membuat PrintJob, SQLite, atau auto-print.');
  output('commonMsgIdVerified: tetap false.');

  final observer = LiveSessionObserver(
    fingerprinter: SessionFingerprinter.random(),
    write: output,
  );
  final states = <LiveConnectionState, int>{};
  final errors = <String, int>{};
  final sessionDone = Completer<void>();
  Future<GiftCatalogResult>? catalogFuture;
  var connected = false;
  var liveEnded = false;

  final connector = TikTokLiveConnector(
    clientFactory: (username) => TikTokLiveClient(username)
        .timeout(const Duration(seconds: 12))
        .maxRetries(2)
        .staleTimeout(const Duration(seconds: 45)),
  );
  final subscriptions = <StreamSubscription<dynamic>>[];

  subscriptions.add(connector.connectionStates.listen((state) {
    states[state] = (states[state] ?? 0) + 1;
    output('[KONEKSI] ${state.name}');
    if (state == LiveConnectionState.connected) connected = true;
  }));
  subscriptions.add(connector.errors.listen((error) {
    final type = error.runtimeType.toString();
    errors[type] = (errors[type] ?? 0) + 1;
    output('[DIAGNOSTIK] gangguan tercatat ($type); isi disembunyikan.');
  }));
  subscriptions.add(connector.giftEvents.listen((event) {
    observer.observeGift(event);
    catalogFuture ??= fetchPublicGiftCatalog(event.roomId);
  }));
  subscriptions.add(connector.activityEvents.listen(observer.observeActivity));
  subscriptions.add(connector.liveEnded.listen((_) {
    liveEnded = true;
    output('[SESI] penanda akhir LIVE diterima.');
    if (!sessionDone.isCompleted) sessionDone.complete();
  }));

  var connectionFailed = false;
  try {
    try {
      await connector
          .connect(username: cleanUsername)
          .timeout(const Duration(minutes: 2));
      connected = true;
    } on Object catch (error) {
      connectionFailed = true;
      output(
        '[KONEKSI] gagal/timeout saat sambungan awal (${error.runtimeType}); '
        'detail internal disembunyikan.',
      );
    }
    if (!connectionFailed) {
      output('[KONEKSI] handshake LIVE berhasil; observasi dimulai.');
      await Future.any<void>([
        Future<void>.delayed(duration),
        sessionDone.future,
      ]);
    }
  } finally {
    try {
      await connector.disconnect().timeout(const Duration(seconds: 20));
    } on Object {
      output('[KONEKSI] pemutusan tidak selesai dengan bersih.');
    }
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
    try {
      await connector.dispose().timeout(const Duration(seconds: 10));
    } on Object {
      // Internal transport details are intentionally omitted from public logs.
    }
  }

  GiftCatalogResult catalog = GiftCatalogResult(
    status: GiftCatalogStatus.unavailable,
  );
  final pendingCatalog = catalogFuture;
  if (pendingCatalog != null) {
    try {
      catalog = await pendingCatalog.timeout(const Duration(seconds: 12));
    } on Object {
      catalog = GiftCatalogResult(status: GiftCatalogStatus.unavailable);
    }
  }

  output('');
  output('=== STATUS KONEKSI ===');
  output('Handshake berhasil: ${connected ? 'YA' : 'TIDAK'}');
  for (final state in LiveConnectionState.values) {
    output('Status ${state.name}: ${states[state] ?? 0}');
  }
  final errorCount = errors.values.fold<int>(0, (sum, value) => sum + value);
  output('Gangguan/error: $errorCount; jenis: $errors (isi disembunyikan)');
  output('Penanda LIVE berakhir: ${liveEnded ? 'YA' : 'belum teramati'}');
  if ((states[LiveConnectionState.reconnecting] ?? 0) == 0) {
    output(
      'Reconnect tidak teramati; perilaku reconnect belum dapat '
      'disimpulkan.',
    );
  }
  observer.writeSummary(catalog: catalog);
  await _writeStepSummary(observer, connected, states);

  return connectionFailed || !connected ? 1 : 0;
}

Future<void> _writeStepSummary(
  LiveSessionObserver observer,
  bool connected,
  Map<LiveConnectionState, int> states,
) async {
  final path = Platform.environment['GITHUB_STEP_SUMMARY'];
  if (path == null || path.isEmpty) return;
  final totalFree = observer.activityCounts.values.fold<int>(
    0,
    (sum, count) => sum + count,
  );
  final buffer = StringBuffer()
    ..writeln('# Hasil pengamatan TikTok LIVE')
    ..writeln()
    ..writeln('| Pemeriksaan | Hasil |')
    ..writeln('|---|---:|')
    ..writeln('| Handshake | ${connected ? 'berhasil' : 'gagal'} |')
    ..writeln('| Gift | ${observer.giftEvents} |')
    ..writeln('| Event Free | $totalFree |')
    ..writeln('| Follow | ${observer.activityCounts['follow']} |')
    ..writeln('| Share | ${observer.activityCounts['share']} |')
    ..writeln('| Like | ${observer.activityCounts['like']} |')
    ..writeln('| Comment | ${observer.activityCounts['comment']} |')
    ..writeln('| Join | ${observer.activityCounts['join']} |')
    ..writeln(
      '| Reconnect terlihat | '
      '${states[LiveConnectionState.reconnecting] ?? 0} |',
    )
    ..writeln()
    ..writeln(
      'commonMsgIdVerified tetap false. Tidak menyertakan payload mentah, '
      'isi komentar, atau identitas penonton.',
    );
  await File(path).writeAsString(buffer.toString(), mode: FileMode.append);
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num && value.isFinite && value == value.roundToDouble()) {
    return value.toInt();
  }
  if (value is String) return int.tryParse(value.trim());
  return null;
}

bool _isPresent(String? value) {
  final clean = value?.trim();
  return clean != null && clean.isNotEmpty && clean != '0';
}

String _safeName(String value) {
  final clean = value.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ').trim();
  if (clean.length <= 48) return clean;
  return '${clean.substring(0, 48)}…';
}

Future<void> main(List<String> args) async {
  String? username;
  var durationSeconds = 300;
  for (var index = 0; index < args.length; index++) {
    if (args[index] == '--username' && index + 1 < args.length) {
      username = args[++index];
    } else if (args[index] == '--duration-seconds' && index + 1 < args.length) {
      final parsed = int.tryParse(args[++index]);
      if (parsed == null) {
        stderr.writeln('Durasi harus berupa angka.');
        exitCode = 64;
        return;
      }
      durationSeconds = parsed;
    } else {
      stderr.writeln('Argumen tidak dikenali.');
      exitCode = 64;
      return;
    }
  }

  const allowedDurations = [180, 300, 480];
  if (username == null || !allowedDurations.contains(durationSeconds)) {
    stderr.writeln(
      'Gunakan --username NAMA_AKUN dan --duration-seconds 180|300|480.',
    );
    exitCode = 64;
    return;
  }
  exitCode = await runProbe(
    username: username,
    duration: Duration(seconds: durationSeconds),
  );
}
