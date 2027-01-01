import 'package:pfp_printer/pfp_printer.dart';

abstract interface class AppSettingsRepository {
  Future<PrintQueueSettings> getPrintQueueSettings();
  Future<void> setPrintQueueSettings(PrintQueueSettings settings);
  Future<FreeActivitySettings> getFreeEventSettings();
  Future<void> setFreeEventEnabled(LiveActivityKind kind, bool enabled);
}

final class SqliteAppSettingsRepository implements AppSettingsRepository {
  const SqliteAppSettingsRepository(this._store);

  final SqliteGiftEventStore _store;

  @override
  Future<PrintQueueSettings> getPrintQueueSettings() =>
      _store.getPrintQueueSettings();

  @override
  Future<void> setPrintQueueSettings(PrintQueueSettings settings) =>
      _store.setPrintQueueSettings(settings);

  @override
  Future<FreeActivitySettings> getFreeEventSettings() =>
      _store.getFreeEventSettings();

  @override
  Future<void> setFreeEventEnabled(
    LiveActivityKind kind,
    bool enabled,
  ) =>
      _store.setFreeEventEnabled(kind, enabled);
}
