import 'package:material_ui/material_ui.dart';
import 'package:pfp_printer/pfp_printer.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory, getDatabasesPath;

import 'queue_settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final databasePath = '${await getDatabasesPath()}/pfp_printer.db';
  final store = await SqliteGiftEventStore.open(
    databaseFactory: databaseFactory,
    path: databasePath,
  );

  runApp(PfpPrinterApp(store: store));
}

class PfpPrinterApp extends StatelessWidget {
  const PfpPrinterApp({super.key, required this.store});

  final SqliteGiftEventStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PFP Printer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF315B79)),
        useMaterial3: true,
      ),
      home: QueueSettingsScreen(store: store),
    );
  }
}
