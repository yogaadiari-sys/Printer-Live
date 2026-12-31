# Vendored PirateTok source

- Upstream: https://github.com/PirateTok/live-dart
- Release tag: v0.2.1
- Pinned commit: 39249572ec211349020e5d7a2867f9af3ed71229
- Upstream license: 0BSD; the original LICENSE file is preserved beside this note.

## Local changes

This repository vendors the subset of upstream source required for room resolution, WSS transport, reconnect handling, and event decoding; it does not copy unrelated profile/audience helpers. The required transport and event paths have these local changes:

1. The gift protobuf decoder exposes CommonMessageData.msgId and CommonMessageData.logId separately, plus gift-level logId and orderId.
2. The event router carries WebcastResponse.messages[].msgId and WebcastPushFrame.logId as separate envelope metadata.
3. The WSS reader passes those two envelope identifiers to the router without changing their meaning.
4. The public `connected` lifecycle event is emitted only after the WSS handshake succeeds; resolving a room ID alone no longer marks the socket connected.

The local app must still verify on a real LIVE stream that commonMsgId is present and stable before enabling automatic print processing. No identifier is synthesized and no alternate identifier is silently substituted for commonMsgId.
