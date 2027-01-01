import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer/pfp_printer.dart' show GiftTier;
import 'package:pfp_printer_app/engine/printer_audio_manager.dart';
import 'package:pfp_printer_app/engine/printer_companion_video.dart';
import 'package:pfp_printer_app/engine/synthetic_print_job.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test.pfp_printer/media');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'playSound') return true;
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('switches directly between active gift slots and default', () async {
    final controller = PrinterCompanionVideoController(channel: channel);
    const sources = PrinterVideoSources(
      defaultLoop: '/app/default.mp4',
      small: '/app/small.mp4',
      large: '/app/large.mp4',
      veryLarge: '/app/very-large.mp4',
      superGift: '/app/super.mp4',
    );

    await controller.playIdle(sources);
    await controller.onJobStarted(
      const SyntheticPrintJob(
        id: 'synthetic-small',
        kind: SyntheticPrintJobKind.gift,
        templateId: '02_small_rose',
        giftTier: GiftTier.small,
      ),
      sources,
    );
    await controller.onJobStarted(
      const SyntheticPrintJob(
        id: 'synthetic-super',
        kind: SyntheticPrintJobKind.gift,
        templateId: '08_super_ruby_crown',
        giftTier: GiftTier.superGift,
      ),
      sources,
    );
    await controller.onJobCompleted(sources);

    expect(calls, hasLength(4));
    expect(
      calls.map((call) => call.method),
      everyElement('setFileSource'),
    );
    expect(
      calls.map((call) => (call.arguments as Map)['path']).toList(),
      [
        '/app/default.mp4',
        '/app/small.mp4',
        '/app/super.mp4',
        '/app/default.mp4',
      ],
    );
  });

  test('synthetic jobs cannot claim a verified common message id', () {
    const job = SyntheticPrintJob(
      id: 'test-only-id',
      kind: SyntheticPrintJobKind.free,
      templateId: '01_free_classic',
    );

    expect(job.isSynthetic, isTrue);
    expect(job.commonMsgIdVerified, isFalse);
    expect(job.toJson()['commonMsgIdVerified'], isFalse);
    expect(job.toJson(), isNot(contains('commonMsgId')));
  });

  test('one audio manager routes sample load, play and stop calls', () async {
    final audio = PrinterAudioManager(channel: channel);
    await audio.loadSample(
      key: 'motor',
      localPath: '/app/audio/motor.wav',
    );

    expect(await audio.play('motor'), isTrue);
    expect(await audio.play('unknown'), isFalse);
    await audio.stopAll();

    expect(
      calls.map((call) => call.method).toList(),
      ['loadSound', 'playSound', 'stopAllSounds'],
    );
  });
}
