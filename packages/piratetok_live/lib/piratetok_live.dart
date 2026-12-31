/// PirateTok Live — TikTok Live connector via WSS.
///
/// PFP Printer pins and locally patches upstream v0.2.1 to preserve the
/// protobuf gift message identifiers required by its internal adapter.
library;

export 'src/client.dart' show TikTokLiveClient;
export 'src/errors.dart';
export 'src/events/types.dart' show EventType, TikTokEvent;
