import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer/pfp_printer.dart';
import 'package:pfp_printer_app/queue_settings_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  String failureMessage = 'The expected widget state was not reached.',
}) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    await tester.pump(const Duration(milliseconds: 16));
    if (condition()) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  fail(failureMessage);
}

Future<void> _waitForSettingsToLoad(WidgetTester tester) async {
  await _pumpUntil(
    tester,
    () => find.byKey(const ValueKey<String>('saveQueueSettings'))
        .evaluate()
        .isNotEmpty,
    failureMessage: 'The settings screen did not finish loading from SQLite.',
  );
}

Future<void> _enterValue(
  WidgetTester tester,
  String key,
  String value,
) async {
  final target = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(target);
  await tester.enterText(target, value);
}

Future<void> _tapAndWaitForSave(WidgetTester tester, String key) async {
  final target = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(target);
  await tester.tap(target);

  if (key == 'saveQueueSettings') {
    await _pumpUntil(
      tester,
      () => tester.widget<FilledButton>(target).onPressed != null,
      failureMessage: 'Queue settings did not finish saving.',
    );
    return;
  }

  await _pumpUntil(
    tester,
    () => tester.widget<SwitchListTile>(target).onChanged != null,
    failureMessage: 'The Free activity setting did not finish saving.',
  );
}

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  late Directory temporaryDirectory;
  late String databasePath;
  late SqliteGiftEventStore store;

  setUp(() async {
    sqfliteFfiInit();
    temporaryDirectory =
        await Directory.systemTemp.createTemp('pfp-queue-settings-');
    databasePath = '${temporaryDirectory.path}/settings.db';
    store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: databasePath,
    );
  });

  tearDown(() async {
    await store.close();
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  testWidgets('loads and persists queue settings through SQLite',
      (tester) async {
    _useTallViewport(tester);
    await tester.pumpWidget(
      MaterialApp(home: QueueSettingsScreen(store: store)),
    );
    await _waitForSettingsToLoad(tester);

    expect(
      tester.widget<TextFormField>(
        find.byKey(const ValueKey<String>('maxWaitingJobs')),
      ).controller!.text,
      '1000',
    );
    expect(
      tester.widget<TextFormField>(
        find.byKey(const ValueKey<String>('maxFreeWaitingJobs')),
      ).controller!.text,
      '800',
    );
    expect(
      tester.widget<TextFormField>(
        find.byKey(const ValueKey<String>('reservedPaidGiftJobs')),
      ).controller!.text,
      '200',
    );

    await _enterValue(tester, 'maxWaitingJobs', '150');
    await _enterValue(tester, 'maxFreeWaitingJobs', '100');
    await _enterValue(tester, 'reservedPaidGiftJobs', '50');
    await _tapAndWaitForSave(tester, 'saveQueueSettings');

    final settings = await store.getPrintQueueSettings();
    expect(settings.maxWaitingJobs, 150);
    expect(settings.maxFreeWaitingJobs, 100);
    expect(settings.reservedPaidGiftJobs, 50);
    expect(find.text('Pengaturan antrean berhasil disimpan.'), findsOneWidget);
  });

  testWidgets('rejects capacities that exceed the total waiting limit',
      (tester) async {
    _useTallViewport(tester);
    await tester.pumpWidget(
      MaterialApp(home: QueueSettingsScreen(store: store)),
    );
    await _waitForSettingsToLoad(tester);

    await _enterValue(tester, 'maxWaitingJobs', '100');
    await _enterValue(tester, 'maxFreeWaitingJobs', '90');
    await _enterValue(tester, 'reservedPaidGiftJobs', '20');
    await _tapAndWaitForSave(tester, 'saveQueueSettings');

    expect(
      find.byKey(const ValueKey<String>('queueSettingsError')),
      findsOneWidget,
    );
    final settings = await store.getPrintQueueSettings();
    expect(settings.maxWaitingJobs, 1000);
    expect(settings.maxFreeWaitingJobs, 800);
    expect(settings.reservedPaidGiftJobs, 200);
  });

  testWidgets(
    'loads and persists all five Free activity switches independently',
    (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(
        MaterialApp(home: QueueSettingsScreen(store: store)),
      );
      await _waitForSettingsToLoad(tester);

      const kinds = [
        LiveActivityKind.join,
        LiveActivityKind.follow,
        LiveActivityKind.share,
        LiveActivityKind.comment,
        LiveActivityKind.like,
      ];

      for (final kind in kinds) {
        final tile = tester.widget<SwitchListTile>(
          find.byKey(ValueKey<String>('freeSetting-${kind.name}')),
        );
        expect(tile.value, isFalse);
      }

      await _tapAndWaitForSave(tester, 'freeSetting-follow');
      await _tapAndWaitForSave(tester, 'freeSetting-like');

      final settings = await store.getFreeEventSettings();
      expect(settings.followEnabled, isTrue);
      expect(settings.likeEnabled, isTrue);
      expect(settings.joinEnabled, isFalse);
      expect(settings.shareEnabled, isFalse);
      expect(settings.commentEnabled, isFalse);

      await store.close();
      store = await SqliteGiftEventStore.open(
        databaseFactory: databaseFactoryFfi,
        path: databasePath,
      );
      final restored = await store.getFreeEventSettings();
      expect(restored.followEnabled, isTrue);
      expect(restored.likeEnabled, isTrue);
      expect(restored.joinEnabled, isFalse);
      expect(restored.shareEnabled, isFalse);
      expect(restored.commentEnabled, isFalse);
    },
  );
}
