import 'package:flutter/services.dart';
import 'package:pfp_printer/pfp_printer.dart' show GiftTier;

import 'synthetic_print_job.dart';

/// Local paths are supplied later by M4's importer/catalog.
class PrinterVideoSources {
  const PrinterVideoSources({
    required this.defaultLoop,
    this.small,
    this.large,
    this.veryLarge,
    this.superGift,
  });

  final String defaultLoop;
  final String? small;
  final String? large;
  final String? veryLarge;
  final String? superGift;

  String sourceFor(SyntheticPrintJob? job) {
    if (job == null || job.kind != SyntheticPrintJobKind.gift) {
      return defaultLoop;
    }
    return switch (job.giftTier) {
      GiftTier.small => small ?? defaultLoop,
      GiftTier.large => large ?? defaultLoop,
      GiftTier.veryLarge => veryLarge ?? defaultLoop,
      GiftTier.superGift => superGift ?? defaultLoop,
      null => defaultLoop,
    };
  }
}

/// Controls one native ExoPlayer instance by replacing its current MediaItem.
class PrinterCompanionVideoController {
  PrinterCompanionVideoController({
    MethodChannel channel = const MethodChannel('pfp_printer/media'),
  }) : _channel = channel;

  final MethodChannel _channel;
  String? _activePath;

  String? get activePath => _activePath;

  Future<void> playIdle(PrinterVideoSources sources) =>
      _activate(sources.defaultLoop);

  Future<void> onJobStarted(
    SyntheticPrintJob job,
    PrinterVideoSources sources,
  ) =>
      _activate(sources.sourceFor(job));

  Future<void> onJobCompleted(PrinterVideoSources sources) =>
      _activate(sources.defaultLoop);

  Future<void> loadDebugFixture() async {
    await _channel.invokeMethod<void>('setDebugFixture');
    _activePath = 'debug-fixture';
  }

  Future<void> pause() => _channel.invokeMethod<void>('pause');

  Future<void> resume() => _channel.invokeMethod<void>('resume');

  Future<void> _activate(String path) async {
    final value = path.trim();
    if (value.isEmpty) {
      throw ArgumentError('A video file path cannot be empty.');
    }
    if (_activePath == value) return;

    await _channel.invokeMethod<void>(
      'setFileSource',
      <String, Object?>{'path': value},
    );
    _activePath = value;
  }
}
