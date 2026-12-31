# PFP Printer Android

This repository is the application source of truth. The active development stage is M1.

## Current code

The first source package adds a platform-neutral LIVE gift-processing core:

- a PFP-owned normalized gift model;
- a thin mapper for the decoded PirateTok gift map;
- a replaceable `LiveConnector` contract;
- message deduplication before combo delta calculation;
- serializable message/combo state and focused regression tests.

The exact PirateTok `0.2.1` source is vendored under `packages/piratetok_live/` and pinned to upstream commit `39249572ec211349020e5d7a2867f9af3ed71229`. The local patch passes `commonMsgId`, `commonLogId`, gift-level `giftLogId`, `orderId`, response `msgId`, and push-frame `logId` to the event callback as separate fields. The original 0BSD license is preserved. The local transport emits `connected` only after the WSS handshake succeeds, not merely after resolving a room ID.

The app-side `TikTokLiveConnector` wraps that client and maps gift events into PFP-owned models. No identifier is invented, and the processor does not substitute `groupId`, `orderId`, or frame IDs for `commonMsgId`.

The PFP-owned `LiveConnector` contract exposes `liveEnded` separately from transport `connectionStates`. PirateTok's room-end control event is translated to a room ID on that stream and stops the reconnect loop. A network disconnect/reconnect does not emit `liveEnded`; consumers can therefore clear session-scoped deduplication only after a genuine room-end event.

A lifecycle correction also records disconnect requests before the room lookup finishes. Once the lookup returns, an early disconnect emits a disconnected state and prevents WSS/reconnect from starting. The connector treats that path as an intentional disconnect rather than a failed connection. The HTTP room lookup itself is not forcibly aborted; the pending lookup must resolve or time out first.

## Explicit implementation limits

- This is the platform-independent M1 core and LIVE transport adapter, not yet the Flutter UI or Android application scaffold.
- No live payload has verified the presence and stability of `common.msgId`; production processing must keep `commonMsgIdVerified: false` until that verification is complete.
- The processor can export/import its state, but a durable local store that atomically persists deduplication state with created print jobs is not implemented yet.
- `diamondCount` remains raw source data. It is not converted into a Coins price or used for gift-tier selection.
- 18 focused regression tests are written and passed in GitHub Actions run [#7](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53006721345), on source commit `7936c6da081a993e591157996f512c46c2906725`: 16 root tests and 2 vendored-package tests.
- Run #7 passed Dart formatting for 12 files in the declared PFP-owned/vendor-test scope, root analyzer, and vendored-package analyzer. Both analyzers reported no issues. The added lifecycle test verifies that an ordinary disconnect does not emit `liveEnded`, while a room-end event emits the room ID and stops reconnect. This does not test a real TikTok LIVE session or WSS/reconnect behavior.
- The workflow `.github/workflows/dart-core-validation.yml` has one path-filtered push trigger on `main`, one job, read-only repository permission, and pinned action revisions. It validates Dart core; it does not build an APK. The vendored upstream library is not reformatted wholesale; the locally patched `client.dart` and vendored tests are included in the formatting check.
- The room-lookup disconnect correction was added in `01c92b4c14ec8d83d1a39b56eb54c7be5a865e11`; the validated `liveEnded` contract and lifecycle tests are on `7936c6da081a993e591157996f512c46c2906725`. Core validation passed in run #7.
- No Flutter scaffold, Android build configuration, or new APK exists yet.

These gates are intentional. Do not enable automatic printing until message identity, persistent transaction handling, and individual Coins prices are verified.
