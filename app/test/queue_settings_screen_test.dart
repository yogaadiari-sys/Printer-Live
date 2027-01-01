import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer/pfp_printer.dart';
import 'package:pfp_printer_app/queue_settings_screen.dart';
import 'package:pfp_printer_app/settings_repository.dart';

class _MemorySettingsRepository implements AppSettingsRepository {
  PrintQueueSettings queueSettings = const PrintQueueSettings();
  FreeActivitySettings freeSettings = const FreeActivitySettings();

  @override
  Future<PrintQueueSettings> getPrintQueueSettings() async => queueSettings;

  @override
  Future<void> setPrintQueueSettings(PrintQueueSettings settings) async {
    settings.validate();
    queueSettings = settings;
  }

  @override
  Future<FreeActivitySettings> getFreeEventSettings() async => freeSettings;

  @override
  Future<void> setFreeEventEnabled(
    LiveActivityKind kind,
    bool enabled,
  ) async {
    freeSettings = freeSettings.withCategory(kind, enabled);
  }
}

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpScreen(
  WidgetTester tester,
  AppSettingsRepository repository,
) async {
  await tester.pumpWidget(
    MaterialApp(home: QueueSettingsScreen(repository: repository)),
  );
  await tester.pump();
  await tester.pump();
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

Future<void> _tapAndPump(WidgetTester tester, String key) async {
  final target = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('loads and saves queue settings using the settings repository',
      (tester) async {
    _useTallViewport(tester);
    final repository = _MemorySettingsRepository();

    await _pumpScreen(tester, repository);

    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey<String>('maxWaitingJobs')),
          )
          .controller!
          .text,
      '1000',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey<String>('maxFreeWaitingJobs')),
          )
          .controller!
          .text,
      '800',
    );
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey<String>('reservedPaidGiftJobs')),
          )
          .controller!
          .text,
      '200',
    );

    await _enterValue(tester, 'maxWaitingJobs', '150');
    await _enterValue(tester, 'maxFreeWaitingJobs', '100');
    await _enterValue(tester, 'reservedPaidGiftJobs', '50');
    await _tapAndPump(tester, 'saveQueueSettings');

    expect(repository.queueSettings.maxWaitingJobs, 150);
    expect(repository.queueSettings.maxFreeWaitingJobs, 100);
    expect(repository.queueSettings.reservedPaidGiftJobs, 50);
    expect(find.text('Pengaturan antrean berhasil disimpan.'), findsOneWidget);
  });

  testWidgets('rejects capacities that exceed the total waiting limit',
      (tester) async {
    _useTallViewport(tester);
    final repository = _MemorySettingsRepository();

    await _pumpScreen(tester, repository);

    await _enterValue(tester, 'maxWaitingJobs', '100');
    await _enterValue(tester, 'maxFreeWaitingJobs', '90');
    await _enterValue(tester, 'reservedPaidGiftJobs', '20');
    await _tapAndPump(tester, 'saveQueueSettings');

    expect(
      find.byKey(const ValueKey<String>('queueSettingsError')),
      findsOneWidget,
    );
    expect(repository.queueSettings.maxWaitingJobs, 1000);
    expect(repository.queueSettings.maxFreeWaitingJobs, 800);
    expect(repository.queueSettings.reservedPaidGiftJobs, 200);
  });

  testWidgets('loads and saves all five Free activity switches independently',
      (tester) async {
    _useTallViewport(tester);
    final repository = _MemorySettingsRepository();

    await _pumpScreen(tester, repository);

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

    await _tapAndPump(tester, 'freeSetting-follow');
    await _tapAndPump(tester, 'freeSetting-like');

    expect(repository.freeSettings.followEnabled, isTrue);
    expect(repository.freeSettings.likeEnabled, isTrue);
    expect(repository.freeSettings.joinEnabled, isFalse);
    expect(repository.freeSettings.shareEnabled, isFalse);
    expect(repository.freeSettings.commentEnabled, isFalse);
  });
}
