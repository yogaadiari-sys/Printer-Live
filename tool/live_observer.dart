import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:pfp_printer/pfp_printer.dart';

const _defaultDurationSeconds = 300;
const _minimumDurationSeconds = 30;
const _maximumDurationSeconds = 480;

Future<void> main(List<String> args) async {
  final options = _parseArguments(args);
  if (options == null) {
    stderr.writeln(
      'Gunakan: dart run tool/live_observer.dart '
      '--username NAMA_AKUN [--duration-seconds 300]',
    );
    exitCode = 64;
    return;
  }

  final connector = TikTokLiveConnector();
  final observer = _SessionObserver();
  final liveEnded = Completer<void>();
  Future<_GiftCatalogResult>? catalogFuture;
  final subscriptions = <StreamSubscription<dynamic>>[];

  subscriptions.add(
    connector.connectionStates.listen(observer.recordState),
  );
  subscriptions.add(
    connector.errors.listen((error) {
      observer.recordError(error);
      stdout.writeln(
        '[DIAGNOSTIK] gangguan koneksi/event (${error.runtimeType})',
      );
    }),
  );
  subscriptions.add(
    connector.liveEnded.listen((_) {
      observer.liveEndedReceived = true;
      stdout.writeln('[LIVE] sesi LIVE mengirim penanda berakhir.');
      if (!liveEnded.isCompleted) liveEnded.complete();
    }),
  );
  subscriptions.add(
    connector.giftEvents.listen((event) {
      stdout.writeln(observer.recordGift(event));
      catalogFuture ??= _fetchGiftCatalog(event.roomId);
    }),
  );
  subscriptions.add(
    connector.activityEvents.listen((event) {
      stdout.writeln(observer.recordActivity(event));
    }),
  );

  stdout.writeln('PFP Printer — pengamat TikTok LIVE (tanpa APK)');
  stdout.writeln('Durasi observasi maksimal: ${options.durationSeconds} detik.');
  stdout.writeln(
    'Log tidak memuat username, nama tampilan, ID mentah, atau isi komentar.',
  );
  stdout.writeln('PrintJob, antrean, SQLite, dan auto-print: TIDAK dijalankan.');
  stdout.writeln('commonMsgIdVerified produksi: false (tidak diubah).');

  var connected = false;
  try {
    await connector.connect(username: options.username);
    connected = true;
    stdout.writeln('[KONEKSI] tersambung ke sesi LIVE publik.');
  } on Object catch (error) {
    observer.connectionFailureType = error.runtimeType.toString();
    stdout.writeln(
      '[KONEKSI] gagal tersambung (${observer.connectionFailureType}). '
      'Tidak ada kredensial pribadi yang digunakan.',
    );
  }

  if (connected) {
    await Future.any<void>([
      Future<void>.delayed(Duration(seconds: options.durationSeconds)),
      liveEnded.future,
    ]);
  }

  try {
    await connector.disconnect();
  } on Object catch (error) {
    observer.recordError(error);
  }

  if (catalogFuture != null) {
    observer.catalogResult = await catalogFuture;
  }

  observer.printSummary();
  await _writeActionsSummary(observer);

  for (final subscription in subscriptions) {
    await subscription.cancel();
  }
  await connector.dispose();

  if (!connected) exitCode = 2;
}

class _ObserverOptions {
  const _ObserverOptions({
    required this.username,
    required this.durationSeconds,
  });

  final String username;
  final int durationSeconds;
}

_ObserverOptions? _parseArguments(List<String> args) {
  String? username;
  var durationSeconds = _defaultDurationSeconds;

  for (var index = 0; index < args.length; index++) {
    final argument = args[index];
    if (argument == '--username' && index + 1 < args.length) {
      username = args[++index].trim().replaceFirst(RegExp(r'^@'), '');
    } else if (argument == '--duration-seconds' && index + 1 < args.length) {
      final parsed = int.tryParse(args[++index]);
      if (parsed == null) return null;
      durationSeconds = parsed;
    } else {
      return null;
    }
  }

  if (username == null ||
      !RegExp(r'^[A-Za-z0-9._]{1,64}$').hasMatch(username) ||
      durationSeconds < _minimumDurationSeconds ||
      durationSeconds > _maximumDurationSeconds) {
    return null;
  }

  return _ObserverOptions(
    username: username,
    durationSeconds: durationSeconds,
  );
}

/// SHA-256 fingerprints use a random, per-run salt and are never persisted.
class _SessionFingerprint {
  _SessionFingerprint()
      : _salt = List<int>.generate(32, (_) => Random.secure().nextInt(256));

  final List<int> _salt;

  String of(String purpose, String value) {
    final bytes = <int>[
      ..._salt,
      ...utf8.encode('$purpose\u0000$value'),
    ];
    return sha256.convert(bytes).toString().substring(0, 12);
  }
}

class _ComboState {
  _ComboState({
    required this.lastRepeatCount,
    required this.isFinal,
    Set<String>? messageFingerprints,
  }) : messageFingerprints = messageFingerprints ?? <String>{};

  final int lastRepeatCount;
  final bool isFinal;
  final Set<String> messageFingerprints;
}

class _ComboObservation {
  const _ComboObservation(this.label, this.delta);

  final String label;
  final int? delta;
}

class _SessionObserver {
  final _fingerprints = _SessionFingerprint();
  final Map<String, String> _messageShapeByFingerprint = {};
  final Map<String, _ComboState> _comboByFingerprint = {};
  final Map<String, int> _activityCounts = {
    for (final kind in LiveActivityKind.values) kind.name: 0,
  };
  final Map<int, Set<int>> _rawDiamondValuesByGift = {};
  final Map<String, int> _identifierPresence = {
    'commonMsgId': 0,
    'commonLogId': 0,
    'giftLogId': 0,
    'orderId': 0,
    'responseMessageMsgId': 0,
    'pushFrameLogId': 0,
  };

  int connectionCount = 0;
  int reconnectCount = 0;
  int disconnectCount = 0;
  int connectionErrorCount = 0;
  int giftEventCount = 0;
  int missingCommonMsgId = 0;
  int repeatedMessageSameShape = 0;
  int repeatedMessageChangedShape = 0;
  int comboStartCount = 0;
  int comboUpdateCount = 0;
  int comboFinalCount = 0;
  int comboRegressionCount = 0;
  int malformedComboCount = 0;
  int possibleGroupReuseCount = 0;
  int commentsWithTextCount = 0;
  int commentsWithoutTextCount = 0;
  int likeReportedCountSum = 0;
  int? latestLikeTotal;
  bool liveEndedReceived = false;
  String? connectionFailureType;
  String? lastErrorType;
  _GiftCatalogResult? catalogResult;

  void recordState(LiveConnectionState state) {
    stdout.writeln('[KONEKSI] $state');
    switch (state) {
      case LiveConnectionState.connected:
        connectionCount++;
      case LiveConnectionState.reconnecting:
        reconnectCount++;
      case LiveConnectionState.disconnected:
        disconnectCount++;
      case LiveConnectionState.connecting:
      case LiveConnectionState.failed:
        break;
    }
  }

  void recordError(Object error) {
    connectionErrorCount++;
    lastErrorType = error.runtimeType.toString();
  }

  String recordGift(NormalizedGiftEvent event) {
    giftEventCount++;

    final identifiers = <String, String?>{
      'commonMsgId': event.commonMsgId,
      'commonLogId': event.commonLogId,
      'giftLogId': event.giftLogId,
      'orderId': event.orderId,
      'responseMessageMsgId': event.responseMessageMsgId,
      'pushFrameLogId': event.pushFrameLogId,
    };
    for (final entry in identifiers.entries) {
      if (_isPresent(entry.value)) {
        _identifierPresence[entry.key] = _identifierPresence[entry.key]! + 1;
      }
    }

    final messageId = event.commonMsgId;
    String messageFingerprint = 'tidak-ada';
    var messageRelation = 'ID tidak tersedia';
    if (_isPresent(messageId)) {
      messageFingerprint = _fingerprints.of('common-message', messageId!);
      final roomFingerprint = _fingerprints.of('room', event.roomId);
      final senderFingerprint = _isPresent(event.senderUserId)
          ? _fingerprints.of('sender', event.senderUserId!)
          : 'no-sender';
      final groupFingerprint = event.groupId == null
          ? 'no-group'
          : _fingerprints.of('group', event.groupId.toString());
      final shapeFingerprint = _fingerprints.of(
        'gift-shape',
        [
          roomFingerprint,
          event.giftId,
          event.giftType,
          event.repeatCount,
          event.repeatEnd,
          senderFingerprint,
          groupFingerprint,
          event.diamondCountPerUnit,
        ].join('|'),
      );
      final previousShape = _messageShapeByFingerprint[messageFingerprint];
      if (previousShape == null) {
        _messageShapeByFingerprint[messageFingerprint] = shapeFingerprint;
        messageRelation = 'pertama';
      } else if (previousShape == shapeFingerprint) {
        repeatedMessageSameShape++;
        messageRelation = 'ID sama, bentuk sama (kemungkinan retransmisi)';
      } else {
        repeatedMessageChangedShape++;
        messageRelation = 'PERHATIAN: ID sama, data event berubah';
      }
    } else {
      missingCommonMsgId++;
    }

    final combo = _observeCombo(
      event,
      messageFingerprint == 'tidak-ada' ? null : messageFingerprint,
    );
    final senderFingerprint = _isPresent(event.senderUserId)
        ? _fingerprints.of('sender', event.senderUserId!)
        : 'tidak-tersedia';
    final groupFingerprint = event.groupId == null
        ? 'tidak-tersedia'
        : _fingerprints.of('group', event.groupId.toString());
    final idAvailability = identifiers.entries
        .map(
          (entry) =>
              '${_shortIdName(entry.key)}=${_isPresent(entry.value) ? 'ada' : 'tidak'}',
        )
        .join(' ');
    final rawDiamond = event.diamondCountPerUnit?.toString() ?? 'tidak-ada';

    _rawDiamondValuesByGift
        .putIfAbsent(event.giftId, () => <int>{})
        .add(event.diamondCountPerUnit ?? -1);

    return '[GIFT] giftId=${event.giftId} type=${event.giftType} '
        'repeatCount=${event.repeatCount} repeatEnd=${event.repeatEnd} '
        'groupHash=$groupFingerprint senderHash=$senderFingerprint '
        'msgHash=$messageFingerprint message=$messageRelation '
        'combo=${combo.label} delta=${combo.delta?.toString() ?? '-'} '
        'nilaiSumberDiamondMentah=$rawDiamond (BUKAN otomatis Coins) '
        'ID: $idAvailability';
  }

  _ComboObservation _observeCombo(
    NormalizedGiftEvent event,
    String? messageFingerprint,
  ) {
    if (!event.isCombo) {
      return const _ComboObservation('bukan-combo', null);
    }

    final senderId = event.senderUserId?.trim();
    final groupId = event.groupId;
    if (senderId == null ||
        senderId.isEmpty ||
        senderId == '0' ||
        groupId == null ||
        groupId <= 0 ||
        event.repeatCount <= 0 ||
        (event.repeatEnd != 0 && event.repeatEnd != 1)) {
      malformedComboCount++;
      return const _ComboObservation('payload-combo-tidak-valid', null);
    }

    final roomFingerprint = _fingerprints.of('room', event.roomId);
    final senderFingerprint = _fingerprints.of('sender', senderId);
    final streakFingerprint = _fingerprints.of(
      'streak-key',
      '$roomFingerprint|$senderFingerprint|${event.giftId}|$groupId',
    );
    final previous = _comboByFingerprint[streakFingerprint];

    if (previous == null) {
      comboStartCount++;
      _comboByFingerprint[streakFingerprint] = _ComboState(
        lastRepeatCount: event.repeatCount,
        isFinal: event.repeatEnd == 1,
        messageFingerprints: {
          if (messageFingerprint != null) messageFingerprint,
        },
      );
      if (event.repeatEnd == 1) comboFinalCount++;
      return _ComboObservation(
        event.repeatEnd == 1 ? 'combo-langsung-final' : 'awal-combo',
        event.repeatCount,
      );
    }

    if (previous.isFinal) {
      final newMessage = messageFingerprint != null &&
          !previous.messageFingerprints.contains(messageFingerprint);
      if (event.repeatCount == 1 && event.repeatEnd == 0 && newMessage) {
        possibleGroupReuseCount++;
        comboStartCount++;
        _comboByFingerprint[streakFingerprint] = _ComboState(
          lastRepeatCount: event.repeatCount,
          isFinal: false,
          messageFingerprints: {messageFingerprint},
        );
        return const _ComboObservation(
          'kemungkinan-groupId-dipakai-ulang (perlu tinjau)',
          1,
        );
      }
      if (messageFingerprint != null) {
        previous.messageFingerprints.add(messageFingerprint);
      }
      return const _ComboObservation(
        'event-setelah-final (replay/reuse belum dapat dibedakan)',
        null,
      );
    }

    if (messageFingerprint != null) {
      previous.messageFingerprints.add(messageFingerprint);
    }
    if (event.repeatCount < previous.lastRepeatCount) {
      comboRegressionCount++;
      return const _ComboObservation('jumlah-combo-menurun', null);
    }

    final delta = event.repeatCount - previous.lastRepeatCount;
    if (delta > 0) comboUpdateCount++;
    if (event.repeatEnd == 1) comboFinalCount++;

    _comboByFingerprint[streakFingerprint] = _ComboState(
      lastRepeatCount: event.repeatCount,
      isFinal: event.repeatEnd == 1,
      messageFingerprints: previous.messageFingerprints,
    );

    if (event.repeatEnd == 1 && delta == 0) {
      return const _ComboObservation('combo-selesai-tanpa-unit-baru', 0);
    }
    if (event.repeatEnd == 1) {
      return _ComboObservation('combo-selesai', delta);
    }
    return _ComboObservation(
      delta > 0 ? 'pembaruan-combo' : 'hitungan-tetap',
      delta,
    );
  }

  String recordActivity(NormalizedLiveActivityEvent event) {
    _activityCounts[event.kind.name] =
        (_activityCounts[event.kind.name] ?? 0) + 1;

    if (event.kind == LiveActivityKind.comment) {
      if (event.hasContent) {
        commentsWithTextCount++;
      } else {
        commentsWithoutTextCount++;
      }
      return '[FREE] comment diterima; isi disembunyikan; '
          'ID pengirim=${event.hasActor ? 'tersedia' : 'tidak-tersedia'}; '
          'isi-komentar=${event.hasContent ? 'ada' : 'kosong'}';
    }

    if (event.kind == LiveActivityKind.like) {
      likeReportedCountSum += event.likeCount ?? 0;
      latestLikeTotal = event.likeTotal ?? latestLikeTotal;
      return '[FREE] like diterima; count=${event.likeCount ?? 'tidak-ada'}; '
          'total=${event.likeTotal ?? 'tidak-ada'}; '
          'ID pengirim=${event.hasActor ? 'tersedia' : 'tidak-tersedia'}';
    }

    return '[FREE] ${event.kind.name} diterima; '
        'ID pengirim=${event.hasActor ? 'tersedia' : 'tidak-tersedia'}; '
        'responseMsgId=${_isPresent(event.responseMessageMsgId) ? 'ada' : 'tidak'}; '
        'pushFrameLogId=${_isPresent(event.pushFrameLogId) ? 'ada' : 'tidak'}';
  }

  void printSummary() {
    stdout.writeln('');
    stdout.writeln('========== RINGKASAN SESI ==========');
    stdout.writeln('Koneksi berhasil: ${connectionCount > 0 ? 'YA' : 'TIDAK'}');
    stdout.writeln('Reconnect: $reconnectCount; disconnect: $disconnectCount');
    stdout.writeln('Gangguan/error tercatat: $connectionErrorCount');
    if (lastErrorType != null) {
      stdout.writeln('Jenis error terakhir: $lastErrorType');
    }
    stdout.writeln(
      'Sinyal LIVE berakhir diterima: ${liveEndedReceived ? 'YA' : 'belum'}',
    );
    stdout.writeln('Gift diterima: $giftEventCount');
    stdout.writeln(
      'commonMsgId tersedia: ${_identifierPresence['commonMsgId']} / $giftEventCount',
    );
    stdout.writeln('commonMsgId tidak tersedia: $missingCommonMsgId');
    stdout.writeln('ID pesan berulang, bentuk sama: $repeatedMessageSameShape');
    stdout.writeln(
      'ID pesan berulang, bentuk berubah: $repeatedMessageChangedShape',
    );
    stdout.writeln(
      'Combo awal: $comboStartCount; pembaruan: $comboUpdateCount; final: $comboFinalCount',
    );
    stdout.writeln(
      'Combo menurun: $comboRegressionCount; payload combo tidak valid: $malformedComboCount',
    );
    stdout.writeln(
      'Kemungkinan groupId dipakai ulang setelah final: $possibleGroupReuseCount',
    );
    stdout.writeln('Event Free: $_activityCounts');
    stdout.writeln(
      'Jumlah nilai Like count yang dilaporkan (bukan hitungan unik): $likeReportedCountSum',
    );
    stdout.writeln(
      'Total Like terakhir yang dilaporkan: ${latestLikeTotal ?? 'belum ada'}',
    );
    stdout.writeln(
      'Komentar masuk: ${_activityCounts['comment']}; isi komentar tidak disimpan/cetak.',
    );
    _printIdentifierSummary();
    _printCatalogSummary();
    stdout.writeln('commonMsgIdVerified produksi: TETAP false.');
    stdout.writeln('Tidak ada PrintJob, transaksi SQLite, atau auto-print.');
    stdout.writeln('====================================');
  }

  void _printIdentifierSummary() {
    stdout.writeln('Ketersediaan enam ID pada event gift:');
    for (final entry in _identifierPresence.entries) {
      stdout.writeln('  - ${entry.key}: ${entry.value} / $giftEventCount');
    }
  }

  void _printCatalogSummary() {
    final result = catalogResult;
    if (giftEventCount == 0) {
      stdout.writeln(
        'Katalog hadiah: tidak diminta karena tidak ada gift event.',
      );
      return;
    }
    if (result == null) {
      stdout.writeln('Katalog hadiah: hasil belum tersedia.');
      return;
    }

    stdout.writeln('Katalog hadiah tanpa signing: ${result.status}');
    for (final entry in _rawDiamondValuesByGift.entries) {
      final values =
          entry.value.where((value) => value >= 0).toList()..sort();
      final catalogValue = result.gifts[entry.key];
      if (catalogValue == null) {
        stdout.writeln(
          '  - giftId ${entry.key}: tidak ditemukan di katalog unsigned.',
        );
      } else if (values.isEmpty) {
        stdout.writeln(
          '  - giftId ${entry.key}: katalog diamond_count=$catalogValue; '
          'nilai event tidak tersedia.',
        );
      } else {
        final allMatch = values.every((value) => value == catalogValue);
        stdout.writeln(
          '  - giftId ${entry.key}: nilai event=$values; '
          'katalog diamond_count=$catalogValue; '
          'kecocokan field=${allMatch ? 'COCOK' : 'TIDAK COCOK'}.',
        );
      }
    }
    stdout.writeln(
      'Kecocokan field bukan verifikasi mandiri harga Coins; cocokkan lagi '
      'giftId dan harga pada panel TikTok untuk bukti harga final.',
    );
  }
}

class _GiftCatalogResult {
  const _GiftCatalogResult({required this.status, required this.gifts});

  final String status;
  final Map<int, int> gifts;
}

/// Attempts TikTok's public room gift-list endpoint without signing or cookies.
/// A refusal is reported as unavailable; no signing service or private token
/// fallback is used.
Future<_GiftCatalogResult> _fetchGiftCatalog(String roomId) async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8);

  try {
    final uri = Uri.https(
      'webcast.tiktok.com',
      '/webcast/gift/list/',
      {
        'aid': '1988',
        'app_name': 'tiktok_web',
        'device_platform': 'web_pc',
        'app_language': 'id',
        'browser_language': 'id-ID',
        'browser_name': 'Mozilla',
        'browser_online': 'true',
        'browser_platform': 'Linux x86_64',
        'cookie_enabled': 'true',
        'screen_height': '1080',
        'screen_width': '1920',
        'tz_name': 'Asia/Jakarta',
        'webcast_language': 'id',
        'region': 'ID',
        'sys_region': 'ID',
        'room_id': roomId,
      },
    );
    final request = await client.getUrl(uri);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set(
      HttpHeaders.userAgentHeader,
      'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    );

    final response =
        await request.close().timeout(const Duration(seconds: 8));
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      return _GiftCatalogResult(
        status: 'tidak tersedia (HTTP ${response.statusCode})',
        gifts: const {},
      );
    }

    final body = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 8));
    final decoded = jsonDecode(body);
    if (decoded is! Map) {
      return const _GiftCatalogResult(
        status: 'format respons tidak dikenali',
        gifts: {},
      );
    }

    final statusCode = _asInt(decoded['status_code'] ?? decoded['statusCode']);
    if (statusCode != null && statusCode != 0) {
      return _GiftCatalogResult(
        status: 'ditolak TikTok (status_code=$statusCode)',
        gifts: const {},
      );
    }

    final data = decoded['data'];
    if (data is! Map) {
      return const _GiftCatalogResult(
        status: 'respons tidak berisi data katalog',
        gifts: {},
      );
    }
    final rawGifts = data['gifts'] ?? data['gift_list'] ?? data['giftList'];
    if (rawGifts is! List) {
      return const _GiftCatalogResult(
        status: 'daftar gift tidak tersedia pada respons',
        gifts: {},
      );
    }

    final gifts = <int, int>{};
    for (final rawGift in rawGifts) {
      if (rawGift is! Map) continue;
      final giftId = _asInt(rawGift['id'] ?? rawGift['giftId']);
      final diamondCount =
          _asInt(rawGift['diamond_count'] ?? rawGift['diamondCount']);
      if (giftId != null &&
          giftId > 0 &&
          diamondCount != null &&
          diamondCount > 0) {
        gifts[giftId] = diamondCount;
      }
    }

    return _GiftCatalogResult(
      status: gifts.isEmpty
          ? 'respons ada tetapi tidak memuat entri harga valid'
          : 'berhasil membaca ${gifts.length} entri (unsigned)',
      gifts: gifts,
    );
  } on Object catch (error) {
    return _GiftCatalogResult(
      status: 'tidak dapat diakses (${error.runtimeType})',
      gifts: const {},
    );
  } finally {
    client.close(force: true);
  }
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

String _shortIdName(String name) {
  return switch (name) {
    'commonMsgId' => 'common',
    'commonLogId' => 'commonLog',
    'giftLogId' => 'giftLog',
    'orderId' => 'order',
    'responseMessageMsgId' => 'response',
    'pushFrameLogId' => 'frame',
    _ => name,
  };
}

Future<void> _writeActionsSummary(_SessionObserver observer) async {
  final path = Platform.environment['GITHUB_STEP_SUMMARY'];
  if (path == null || path.isEmpty) return;

  final eventTotal = observer._activityCounts.values.fold<int>(
    0,
    (sum, count) => sum + count,
  );
  final buffer = StringBuffer()
    ..writeln('# Hasil pengamatan TikTok LIVE')
    ..writeln()
    ..writeln('| Pemeriksaan | Hasil |')
    ..writeln('|---|---:|')
    ..writeln(
      '| Koneksi berhasil | ${observer.connectionCount > 0 ? 'Ya' : 'Tidak'} |',
    )
    ..writeln('| Event gift | ${observer.giftEventCount} |')
    ..writeln(
      '| commonMsgId tersedia | ${observer._identifierPresence['commonMsgId']} / ${observer.giftEventCount} |',
    )
    ..writeln('| Event Free diterima | $eventTotal |')
    ..writeln('| Follow | ${observer._activityCounts['follow']} |')
    ..writeln('| Share | ${observer._activityCounts['share']} |')
    ..writeln('| Like | ${observer._activityCounts['like']} |')
    ..writeln('| Comment | ${observer._activityCounts['comment']} |')
    ..writeln('| Join | ${observer._activityCounts['join']} |')
    ..writeln(
      '| Dugaan penggunaan ulang groupId | ${observer.possibleGroupReuseCount} |',
    )
    ..writeln()
    ..writeln(
      'commonMsgIdVerified tetap false. Isi komentar, identitas penonton, '
      'payload mentah, PrintJob, dan transaksi SQLite tidak disertakan.',
    );

  await File(path).writeAsString(buffer.toString(), mode: FileMode.append);
}
