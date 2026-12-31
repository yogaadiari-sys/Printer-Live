# PFP Printer Android

This repository is the application source of truth. The active development stage is M1.

## Current code

The first source package adds a platform-neutral LIVE gift-processing core:

- a PFP-owned normalized gift model;
- a thin mapper for the decoded PirateTok gift map;
- a replaceable `LiveConnector` contract;
- message deduplication before combo delta calculation;
- serializable message/combo state and focused regression tests.

The stock `piratetok_live 0.2.1` callback does not expose all message identifiers required by this design. The adapter therefore requires envelope metadata to be supplied separately. It does not invent a message ID or fall back to `groupId`, `orderId`, or frame IDs.

## Explicit implementation limits

- This is the platform-independent M1 core, not yet the Flutter UI or Android application scaffold.
- No live payload has verified the stability of `common.msgId`; production processing must keep `commonMsgIdVerified: false` until that verification is complete.
- The processor can export/import its state, but a durable local store that atomically persists deduplication state with created print jobs is not implemented yet.
- `diamondCount` remains raw source data. It is not converted into a Coins price or used for gift-tier selection.
- No APK was built in this change.

These gates are intentional. Do not enable automatic printing until message identity, persistent transaction handling, and individual Coins prices are verified.
