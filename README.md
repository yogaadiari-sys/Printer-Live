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

A lifecycle correction now records disconnect requests before the room lookup finishes. Once the lookup returns, an early disconnect emits a disconnected state and prevents WSS/reconnect from starting. The connector treats that path as an intentional disconnect rather than a failed connection. The HTTP room lookup itself is not forcibly aborted; the pending lookup must resolve or time out first.

## Explicit implementation limits

- This is the platform-independent M1 core and LIVE transport adapter, not yet the Flutter UI or Android application scaffold.
- No live payload has verified the presence and stability of `common.msgId`; production processing must keep `commonMsgIdVerified: false` until that verification is complete.
- The processor can export/import its state, but a durable local store that atomically persists deduplication state with created print jobs is not implemented yet.
- `diamondCount` remains raw source data. It is not converted into a Coins price or used for gift-tier selection.
- 17 focused regression tests are written and passed in GitHub Actions run [#6](https://github.com/yogaadiari-sys/Printer-Live/actions/runs/53005943653), on source commit `8597d61dde57bf447264c655eda771b5a05c9eff`: 15 root tests and 2 vendored-package tests.
- The same run passed Dart formatting for 12 files in the declared PFP-owned/vendor-test scope, root analyzer, and vendored-package analyzer. Both analyzers reported no issues. This does not test a real TikTok LIVE session or the WSS/reconnect path.
- The workflow `.github/workflows/dart-core-validation.yml` has one path-filtered push trigger on `main`, one job, read-only repository permission, and pinned action revisions. It validates Dart core; it does not build an APK. The vendored upstream library is not reformatted wholesale; the locally patched `client.dart` and vendored tests are included in the formatting check.
- The lifecycle correction was added in `01c92b4c14ec8d83d1a39b56eb54c7be5a865e11`; formatting corrections and the final passing validation are on `8597d61dde57bf447264c655eda771b5a05c9eff`.
- No Flutter scaffold, Android build configuration, or new APK exists yet.

These gates are intentional. Do not enable automatic printing until message identity, persistent transaction handling, and individual Coins prices are verified.
