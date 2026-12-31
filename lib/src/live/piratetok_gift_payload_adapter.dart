import 'normalized_gift_event.dart';

/// Converts PirateTok 0.2.1's decoded gift map into PFP's internal model.
///
/// This class does not import PirateTok types. Transport metadata must be
/// supplied separately because the stock 0.2.1 event callback drops it.
class PirateTokGiftPayloadAdapter {
  const PirateTokGiftPayloadAdapter();

  NormalizedGiftEvent? decode({
    required String roomId,
    required Map<String, dynamic> data,
    required TikTokEnvelopeMetadata metadata,
  }) {
    final normalizedRoomId = roomId.trim();
    if (normalizedRoomId.isEmpty) return null;

    final gift = _stringKeyedMap(data['gift']);
    if (gift == null) return null;

    final giftId = _asInt(data['giftId']) ?? _asInt(gift['id']) ?? 0;
    final giftType = _asInt(gift['type']);
    if (giftId <= 0 || giftType == null) return null;

    final user = _stringKeyedMap(data['user']);
    final diamondCount = _asInt(gift['diamondCount']);
    final groupId = _asInt(data['groupId']);

    return NormalizedGiftEvent(
      roomId: normalizedRoomId,
      commonMsgId: _nonEmpty(metadata.commonMsgId),
      commonLogId: _nonEmpty(metadata.commonLogId),
      giftLogId: _nonEmpty(metadata.giftLogId),
      orderId: _nonEmpty(metadata.orderId),
      responseMessageMsgId: _nonEmpty(metadata.responseMessageMsgId),
      pushFrameLogId: _nonEmpty(metadata.pushFrameLogId),
      giftId: giftId,
      giftName: _asString(gift['name']) ?? '',
      giftType: giftType,
      repeatCount: _asInt(data['repeatCount']) ?? 0,
      repeatEnd: _asInt(data['repeatEnd']) ?? 0,
      groupId: groupId,
      senderUserId: _identifier(user?['id']),
      senderUsername: _nonEmpty(_asString(user?['uniqueId'])),
      senderDisplayName: _nonEmpty(_asString(user?['nickname'])),
      diamondCountPerUnit: diamondCount,
    );
  }

  static Map<String, dynamic>? _stringKeyedMap(Object? value) {
    if (value is! Map) return null;
    final result = <String, dynamic>{};
    for (final entry in value.entries) {
      if (entry.key is String) {
        result[entry.key as String] = entry.value;
      }
    }
    return result;
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    return null;
  }

  static String? _asString(Object? value) {
    if (value is String) return value;
    if (value is int) return value.toString();
    return null;
  }

  static String? _identifier(Object? value) {
    final result = _asString(value)?.trim();
    if (result == null || result.isEmpty || result == '0') return null;
    return result;
  }

  static String? _nonEmpty(String? value) {
    final result = value?.trim();
    if (result == null || result.isEmpty || result == '0') return null;
    return result;
  }
}
