# Vendored PirateTok source

- Upstream: https://github.com/PirateTok/live-dart
- Release tag: v0.2.1
- Pinned commit: 39249572ec211349020e5d7a2867f9af3ed71229
- Upstream license: 0BSD; the original LICENSE file is preserved beside this note.

## Local changes

Only the transport metadata path is patched:

1. The gift protobuf decoder exposes CommonMessageData.msgId and CommonMessageData.logId separately, plus gift-level logId and orderId.
2. The event router carries WebcastResponse.messages[].msgId and WebcastPushFrame.logId as separate envelope metadata.
3. The WSS reader passes those two envelope identifiers to the router without changing their meaning.

The local app must still verify on a real LIVE stream that commonMsgId is present and stable before enabling automatic print processing. No identifier is synthesized and no alternate identifier is silently substituted for commonMsgId.
