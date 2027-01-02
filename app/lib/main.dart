import 'package:material_ui/material_ui.dart';
import 'package:pfp_printer/pfp_printer.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory, getDatabasesPath;

import 'queue_settings_screen.dart';
import 'settings_repository.dart';
import 'task1_device_eval_screen.dart';

const _deviceEvalBuild = bool.fromEnvironment('PFP_DEVICE_EVAL');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_deviceEvalBuild) {
    runApp(const Task1DeviceEvalApp());
    return;
  }

  final databasePath = '${await getDatabasesPath()}/pfp_printer.db';
  final store = await SqliteGiftEventStore.open(
    databaseFactory: databaseFactory,
    path: databasePath,
  );

  runApp(
    PfpPrinterApp(
      repository: SqliteAppSettingsRepository(store),
    ),
  );
}

class PfpPrinterApp extends StatelessWidget {
  const PfpPrinterApp({super.key, required this.repository});

  final AppSettingsRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PFP Printer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF315B79)),
        useMaterial3: true,
      ),
      home: QueueSettingsScreen(repository: repository),
    );
  }
}
