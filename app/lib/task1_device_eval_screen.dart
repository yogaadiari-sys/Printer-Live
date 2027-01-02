import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:pfp_printer/pfp_printer.dart' show GiftTier;

import 'engine/printer_artwork_composer.dart';
import 'engine/printer_artwork_to_curl.dart';
import 'engine/printer_engine_canvas.dart';
import 'engine/printer_stage.dart';
import 'engine/runtime_asset_archive.dart';
import 'engine/synthetic_print_job.dart';
import 'engine/task1_free_small_runtime.dart';

class Task1DeviceEvalApp extends StatelessWidget {
  const Task1DeviceEvalApp({super.key});

  static const String validatedSourceSha = String.fromEnvironment(
    'PFP_VALIDATED_SOURCE_SHA',
    defaultValue: 'source-sha-unavailable',
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PFP Printer — M2 Device Evaluation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF315B79),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const Task1DeviceEvalScreen(
        validatedSourceSha: validatedSourceSha,
      ),
    );
  }
}

enum _DeviceEvalCardMode { free, giftSmallRose, giftSmallRibbon }

class Task1DeviceEvalScreen extends StatefulWidget {
  const Task1DeviceEvalScreen({
    super.key,
    required this.validatedSourceSha,
  });

  final String validatedSourceSha;

  @override
  State<Task1DeviceEvalScreen> createState() => _Task1DeviceEvalScreenState();
}

class _Task1DeviceEvalScreenState extends State<Task1DeviceEvalScreen> {
  static const List<String> _sheetTemplates = [
    'T1',
    'T2',
    'T3',
    'T4',
    'T5',
    'T6',
  ];

  RuntimeAssetArchive? _archive;
  PrinterStageImages? _images;
  PreparedFreeSmallSheet? _sheet;
  Task1FreeSmallRuntime? _runtime;
  SyntheticPrintJob? _job;

  String _sheetTemplateId = 'T1';
  _DeviceEvalCardMode _cardMode = _DeviceEvalCardMode.free;
  bool _loading = true;
  bool _completed = false;
  int? _awaitingSlot;
  int _nextCardSignal = 0;
  int _engineGeneration = 0;
  int _prepareGeneration = 0;
  String _status = 'Menyiapkan aset dan lembar uji…';
  String? _error;

  String get _cardTemplateId => switch (_cardMode) {
    _DeviceEvalCardMode.free => '01_free_classic',
    _DeviceEvalCardMode.giftSmallRose => '02_small_rose',
    _DeviceEvalCardMode.giftSmallRibbon => '03_small_ribbon',
  };

  bool get _isFreeMode => _cardMode == _DeviceEvalCardMode.free;

  @override
  void initState() {
    super.initState();
    _prepareCurrentSheet();
  }

  @override
  void dispose() {
    _prepareGeneration++;
    _sheet?.dispose();
    _images?.dispose();
    super.dispose();
  }

  Future<void> _prepareCurrentSheet() async {
    final request = ++_prepareGeneration;
    final previousSheet = _sheet;

    setState(() {
      _loading = true;
      _completed = false;
      _awaitingSlot = null;
      _nextCardSignal = 0;
      _sheet = null;
      _runtime = null;
      _job = null;
      _error = null;
      _status = 'Menyiapkan $_sheetTemplateId…';
    });

    await WidgetsBinding.instance.endOfFrame;
    previousSheet?.dispose();

    PrinterStageImages? newlyLoadedImages;
    PreparedFreeSmallSheet? preparedSheet;
    try {
      final archive = _archive ?? await RuntimeAssetArchive.load();
      final images = _images ?? await PrinterStageImages.load(archive);
      if (_images == null) newlyLoadedImages = images;

      final slotCount = PrinterArtworkToCurl.readSlotCount(
        archive,
        _sheetTemplateId,
      );
      final avatarBytes = await _createDemoAvatar();
      final composer = PrinterArtworkComposer(archive);
      preparedSheet = await composer.prepareFreeSmallSheetWithGeometry(
        sheetTemplateId: _sheetTemplateId,
        cards: [
          for (var index = 0; index < slotCount; index++)
            PrinterCardArtworkInput(
              templateId: _cardTemplateId,
              avatarBytes: avatarBytes,
              displayName: 'DEMO USER ${index + 1}',
              gratitudeText: 'TERIMA KASIH',
              followText: 'IKUTI AKUN',
            ),
        ],
      );

      final slotOrder = Task1FreeSmallMotionProfile.shuffledSlotOrder(
        slotCount,
        random: math.Random(DateTime.now().microsecondsSinceEpoch),
      );
      final runtime = Task1FreeSmallRuntime(
        sheet: preparedSheet,
        slotOrder: slotOrder,
      );
      final job = SyntheticPrintJob(
        id: 'device-eval-$_sheetTemplateId-${_cardMode.name}',
        kind: _isFreeMode
            ? SyntheticPrintJobKind.free
            : SyntheticPrintJobKind.gift,
        templateId: _cardTemplateId,
        giftTier: _isFreeMode ? null : GiftTier.small,
      );

      if (!mounted || request != _prepareGeneration) {
        preparedSheet.dispose();
        if (_images == null) newlyLoadedImages?.dispose();
        return;
      }

      setState(() {
        _archive = archive;
        _images = images;
        _sheet = preparedSheet;
        _runtime = runtime;
        _job = job;
        _loading = false;
        _engineGeneration++;
        _status = 'Mekanisme siap — $slotCount slot';
      });
    } catch (error) {
      preparedSheet?.dispose();
      if (_images == null) newlyLoadedImages?.dispose();
      if (!mounted || request != _prepareGeneration) return;
      setState(() {
        _loading = false;
        _error = error.toString();
        _status = 'Persiapan gagal';
      });
    }
  }

  Future<Uint8List> _createDemoAvatar() async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      const ui.Rect.fromLTWH(0, 0, 512, 512),
      ui.Paint()
        ..shader = ui.Gradient.linear(
          const ui.Offset(30, 20),
          const ui.Offset(480, 500),
          const [
            ui.Color(0xFFDDEBF3),
            ui.Color(0xFF8BAFC5),
          ],
        ),
    );
    canvas.drawOval(
      const ui.Rect.fromLTWH(76, 300, 360, 260),
      ui.Paint()..color = const ui.Color(0xFF244F69),
    );
    canvas.drawCircle(
      const ui.Offset(256, 210),
      112,
      ui.Paint()..color = const ui.Color(0xFFCE956F),
    );
    canvas.drawOval(
      const ui.Rect.fromLTWH(186, 185, 30, 12),
      ui.Paint()..color = const ui.Color(0xFF263746),
    );
    canvas.drawOval(
      const ui.Rect.fromLTWH(296, 185, 30, 12),
      ui.Paint()..color = const ui.Color(0xFF263746),
    );
    canvas.drawArc(
      const ui.Rect.fromLTWH(214, 220, 84, 54),
      0.15,
      2.8,
      false,
      ui.Paint()
        ..color = const ui.Color(0xFF8C4E40)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 7,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(512, 512);
    picture.dispose();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw StateError('Avatar demo tidak dapat dienkode.');
      }
      return Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  }

  void _handleAwaitingNextCard(int slotIndex) {
    if (!mounted) return;
    setState(() {
      _awaitingSlot = slotIndex;
      _status = 'Kartu selesai — menunggu kartu berikutnya';
    });
  }

  void _handleCompleted() {
    if (!mounted) return;
    setState(() {
      _awaitingSlot = null;
      _completed = true;
      _status = 'Sheet selesai — standby — curl selesai';
    });
  }

  void _continueWithNextCard() {
    if (_awaitingSlot == null || _loading) return;
    setState(() {
      _nextCardSignal++;
      _status = 'Melanjutkan ke slot ${_awaitingSlot! + 1}…';
      _awaitingSlot = null;
    });
  }

  String _modeLabel(_DeviceEvalCardMode mode) => switch (mode) {
    _DeviceEvalCardMode.free => 'Free',
    _DeviceEvalCardMode.giftSmallRose => 'Gift Small — Rose',
    _DeviceEvalCardMode.giftSmallRibbon => 'Gift Small — Ribbon',
  };

  @override
  Widget build(BuildContext context) {
    final images = _images;
    final runtime = _runtime;
    final job = _job;

    return Scaffold(
      appBar: AppBar(
        title: const Text('M2 — Uji Gerak Printer'),
        actions: [
          IconButton(
            tooltip: 'Ulangi lembar uji',
            onPressed: _loading ? null : _prepareCurrentSheet,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
              child: Row(
                children: [
                  Expanded(
                    child: _selector<String>(
                      label: 'Layout',
                      value: _sheetTemplateId,
                      values: _sheetTemplates,
                      onChanged: (value) {
                        if (value == null || value == _sheetTemplateId) return;
                        setState(() => _sheetTemplateId = value);
                        _prepareCurrentSheet();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<_DeviceEvalCardMode>(
                      initialValue: _cardMode,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Jenis kartu',
                        isDense: true,
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      items: _DeviceEvalCardMode.values
                          .map(
                            (mode) => DropdownMenuItem(
                              value: mode,
                              child: Text(
                                _modeLabel(mode),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: _loading
                          ? null
                          : (mode) {
                              if (mode == null || mode == _cardMode) return;
                              setState(() => _cardMode = mode);
                              _prepareCurrentSheet();
                            },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final side = math.min(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  if (_loading || images == null || runtime == null || job == null) {
                    return Center(
                      child: _error == null
                          ? const CircularProgressIndicator()
                          : Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                _error!,
                                textAlign: TextAlign.center,
                              ),
                            ),
                    );
                  }
                  return Center(
                    child: SizedBox.square(
                      dimension: side,
                      child: PrinterEngineCanvas.task1FreeSmall(
                        key: ValueKey(
                          '$_sheetTemplateId-${_cardMode.name}-$_engineGeneration',
                        ),
                        images: images,
                        job: job,
                        runtime: runtime,
                        nextCardSignal: _nextCardSignal,
                        onAwaitingNextCard: _handleAwaitingNextCard,
                        onCompleted: _handleCompleted,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _status,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_awaitingSlot != null)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _continueWithNextCard,
                        icon: const Icon(Icons.play_arrow),
                        label: Text(
                          'Terima kartu berikutnya — slot ${_awaitingSlot! + 1}',
                        ),
                      ),
                    )
                  else if (_completed)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _prepareCurrentSheet,
                        icon: const Icon(Icons.replay),
                        label: const Text('Ulangi siklus cetak'),
                      ),
                    )
                  else
                    const Text(
                      'Data sintetis • tanpa LIVE / auto-print • audio belum diintegrasikan',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11),
                    ),
                  const SizedBox(height: 5),
                  Text(
                    'VALIDATED_SOURCE_SHA  ${_shortSha(widget.validatedSourceSha)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _selector<T>({
    required String label,
    required T value,
    required List<T> values,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 8,
        ),
      ),
      items: values
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(item.toString(), overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(growable: false),
      onChanged: _loading ? null : onChanged,
    );
  }

  String _shortSha(String value) {
    if (value.length <= 12) return value;
    return value.substring(0, 12);
  }
}
