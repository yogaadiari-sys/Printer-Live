import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer/pfp_printer.dart';
import 'package:pfp_printer_app/queue_settings_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory temporaryDirectory;
  late SqliteGiftEventStore store;

  setUp(() async {
    sqfliteFfiInit();
    temporaryDirectory =
        await Directory.systemTemp.createTemp('pfp-queue-settings-');
    store = await SqliteGiftEventStore.open(
      databaseFactory: databaseFactoryFfi,
      path: '${temporaryDirectory.path}/settings.db',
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
    await tester.pumpWidget(
      MaterialApp(home: QueueSettingsScreen(store: store)),
    );
    await tester.pumpAndSettle();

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

    await tester.enterText(
      find.byKey(const ValueKey<String>('maxWaitingJobs')),
      '150',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('maxFreeWaitingJobs')),
      '100',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('reservedPaidGiftJobs')),
      '50',
    );
    await tester.tap(find.byKey(const ValueKey<String>('saveQueueSettings')));
    await tester.pumpAndSettle();

    final settings = await store.getPrintQueueSettings();
    expect(settings.maxWaitingJobs, 150);
    expect(settings.maxFreeWaitingJobs, 100);
    expect(settings.reservedPaidGiftJobs, 50);
    expect(find.text('Pengaturan antrean berhasil disimpan.'), findsOneWidget);
  });

  testWidgets('rejects capacities that exceed the total waiting limit',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: QueueSettingsScreen(store: store)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('maxWaitingJobs')),
      '100',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('maxFreeWaitingJobs')),
      '90',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('reservedPaidGiftJobs')),
      '20',
    );
    await tester.tap(find.byKey(const ValueKey<String>('saveQueueSettings')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('queueSettingsError')),
      findsOneWidget,
    );
    final settings = await store.getPrintQueueSettings();
    expect(settings.maxWaitingJobs, 1000);
    expect(settings.maxFreeWaitingJobs, 800);
    expect(settings.reservedPaidGiftJobs, 200);
  });
}
