/// Gift data normalized at the boundary of the TikTok LIVE adapter.
///
/// IDs deliberately remain separate. They have different protobuf scopes and
/// must not be substituted for one another without evidence from a real LIVE.
class NormalizedGiftEvent {
  const NormalizedGiftEvent({
    required this.roomId,
    required this.giftId,
    required this.giftName,
    required this.giftType,
    required this.repeatCount,
    required this.repeatEnd,
    this.commonMsgId,
    this.commonLogId,
    this.giftLogId,
    this.orderId,
    this.responseMessageMsgId,
    this.pushFrameLogId,
    this.groupId,
    this.senderUserId,
    this.senderUsername,
    this.senderDisplayName,
    this.diamondCountPerUnit,
  });

  final String roomId;

  /// CommonMessageData.msgId. This is the only current deduplication candidate.
  final String? commonMsgId;

  /// CommonMessageData.logId. Kept as metadata; not a deduplication fallback.
  final String? commonLogId;

  /// WebcastGiftMessage.logId. Kept separate from commonLogId.
  final String? giftLogId;

  /// WebcastGiftMessage.orderId. May link combo updates; not a message ID.
  final String? orderId;

  /// WebcastResponse.messages[].msgId. Envelope-level identifier.
  final String? responseMessageMsgId;

  /// WebcastPushFrame.logId. Used by the transport for ACK.
  final String? pushFrameLogId;

  final int giftId;
  final String giftName;
  final int giftType;
  final int repeatCount;
  final int repeatEnd;
  final int? groupId;
  final String? senderUserId;
  final String? senderUsername;
  final String? senderDisplayName;

  /// Raw value from PirateTok's GiftStruct.diamondCount.
  /// It is not treated as a verified Coins price.
  final int? diamondCountPerUnit;

  bool get isCombo => giftType == 1;
  bool get isFinal => !isCombo || repeatEnd == 1;
}

/// Metadata recovered from the protobuf envelope by the patched transport.
///
/// The stock PirateTok 0.2.1 callback does not provide these values. A future
/// patched adapter must populate them before this payload adapter is used.
class TikTokEnvelopeMetadata {
  const TikTokEnvelopeMetadata({
    this.commonMsgId,
    this.commonLogId,
    this.giftLogId,
    this.orderId,
    this.responseMessageMsgId,
    this.pushFrameLogId,
  });

  final String? commonMsgId;
  final String? commonLogId;
  final String? giftLogId;
  final String? orderId;
  final String? responseMessageMsgId;
  final String? pushFrameLogId;
}
