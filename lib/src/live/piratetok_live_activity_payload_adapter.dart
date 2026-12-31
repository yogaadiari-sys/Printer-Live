import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:piratetok_live/piratetok_live.dart' show EventType;

import 'normalized_live_activity_event.dart';

/// Reduces PirateTok public activity maps to privacy-safe PFP diagnostics.
///
/// Follow and Share are received from PirateTok's convenience sub-events,
/// rather than their parent Social event, to avoid counting one source message
/// twice. Comment text, usernames, display names, and viewer IDs are discarded.
class PirateTokLiveActivityPayloadAdapter {
  const PirateTokLiveActivityPayloadAdapter();

  NormalizedLiveActivityEvent? decode({
    required String eventType,
    required String roomId,
    required Map<String, dynamic> data,
  }) {
    final cleanRoomId = roomId.trim();
    final kind = switch (eventType) {
      EventType.follow => LiveActivityKind.follow,
      EventType.share => LiveActivityKind.share,
      EventType.like => LiveActivityKind.like,
      EventType.chat => LiveActivityKind.comment,
      EventType.join => LiveActivityKind.join,
      _ => null,
    };
    if (cleanRoomId.isEmpty || kind == null) return null;

    final user = _stringKeyedMap(data['user']);
    final content = data['content'];
    final viewerId = _identifier(user?['id']);
    final viewerSessionHash = viewerId == null
        ? null
        : sha256.convert(utf8.encode('$cleanRoomId:$viewerId')).toString();

    return NormalizedLiveActivityEvent(
      roomId: cleanRoomId,
      kind: kind,
      hasActor: viewerSessionHash != null,
      viewerSessionHash: viewerSessionHash,
      hasContent: kind == LiveActivityKind.comment &&
          content is String &&
          content.trim().isNotEmpty,
      likeCount: kind == LiveActivityKind.like ? _asInt(data['count']) : null,
      likeTotal: kind == LiveActivityKind.like ? _asInt(data['total']) : null,
      responseMessageMsgId: _identifier(data['responseMessageMsgId']),
      pushFrameLogId: _identifier(data['pushFrameLogId']),
    );
  }

  static Map<String, dynamic>? _stringKeyedMap(Object? value) {
    if (value is! Map) return null;
    final result = <String, dynamic>{};
    for (final entry in value.entries) {
      if (entry.key is String) result[entry.key as String] = entry.value;
    }
    return result;
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static String? _identifier(Object? value) {
    if (value is int) return value > 0 ? value.toString() : null;
    if (value is String) {
      final clean = value.trim();
      return clean.isNotEmpty && clean != '0' ? clean : null;
    }
    return null;
  }
}
