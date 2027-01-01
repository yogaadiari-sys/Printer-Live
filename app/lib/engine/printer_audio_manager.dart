import 'package:flutter/services.dart';

/// One owner for short mechanical SFX. No invented or unlicensed samples ship.
class PrinterAudioManager {
  PrinterAudioManager({
    MethodChannel channel = const MethodChannel('pfp_printer/media'),
  }) : _channel = channel;

  final MethodChannel _channel;
  final Set<String> _loadedKeys = <String>{};

  Future<void> loadSample({
    required String key,
    required String localPath,
  }) async {
    final normalizedKey = key.trim();
    final path = localPath.trim();
    if (normalizedKey.isEmpty || path.isEmpty) {
      throw ArgumentError('Sound key and local path are required.');
    }
    await _channel.invokeMethod<bool>(
      'loadSound',
      <String, Object?>{'key': normalizedKey, 'path': path},
    );
    _loadedKeys.add(normalizedKey);
  }

  Future<bool> play(String key) async {
    if (!_loadedKeys.contains(key)) return false;
    return await _channel.invokeMethod<bool>(
          'playSound',
          <String, Object?>{'key': key},
        ) ??
        false;
  }

  Future<void> stopAll() => _channel.invokeMethod<void>('stopAllSounds');
}
