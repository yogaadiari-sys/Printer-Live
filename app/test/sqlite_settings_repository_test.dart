import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer/pfp_printer.dart';
import 'package:pfp_printer_app/settings_repository.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'SQLite settings adapter persists queue and Free values on restart',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'pfp-settings-adapter-',
      );
      final databasePath = '${directory.path}/settings.db';
      var store = await SqliteGiftEventStore.open(
        databaseFactory: databaseFactoryFfi,
        path: databasePath,
      );

      try {
        var repository = SqliteAppSettingsRepository(store);

        final defaults = await repository.getPrintQueueSettings();
        expect(defaults.maxWaitingJobs, 1000);
        expect(defaults.maxFreeWaitingJobs, 800);
        expect(defaults.reservedPaidGiftJobs, 200);

        final initialFree = await repository.getFreeEventSettings();
        expect(initialFree.joinEnabled, isFalse);
        expect(initialFree.followEnabled, isFalse);
        expect(initialFree.shareEnabled, isFalse);
        expect(initialFree.commentEnabled, isFalse);
        expect(initialFree.likeEnabled, isFalse);

        await repository.setFreeEventEnabled(LiveActivityKind.follow, true);
        await repository.setFreeEventEnabled(LiveActivityKind.like, true);
        await repository.setPrintQueueSettings(
          const PrintQueueSettings(
            maxWaitingJobs: 150,
            maxFreeWaitingJobs: 100,
            reservedPaidGiftJobs: 50,
          ),
        );

        await store.close();
        store = await SqliteGiftEventStore.open(
          databaseFactory: databaseFactoryFfi,
          path: databasePath,
        );
        repository = SqliteAppSettingsRepository(store);

        final restoredQueue = await repository.getPrintQueueSettings();
        expect(restoredQueue.maxWaitingJobs, 150);
        expect(restoredQueue.maxFreeWaitingJobs, 100);
        expect(restoredQueue.reservedPaidGiftJobs, 50);

        final restoredFree = await repository.getFreeEventSettings();
        expect(restoredFree.joinEnabled, isFalse);
        expect(restoredFree.followEnabled, isTrue);
        expect(restoredFree.shareEnabled, isFalse);
        expect(restoredFree.commentEnabled, isFalse);
        expect(restoredFree.likeEnabled, isTrue);
      } finally {
        await store.close();
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      }
    },
  );
}
