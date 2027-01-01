import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:pfp_printer/pfp_printer.dart' show GiftTier;

import 'engine/print_timeline.dart';
import 'engine/printer_artwork_composer.dart';
import 'engine/printer_engine_canvas.dart';
import 'engine/printer_stage.dart';
import 'engine/printer_task1_motion.dart';
import 'engine/runtime_asset_archive.dart';
import 'engine/synthetic_print_job.dart';

/// Debug-only manual harness for the complete Free / Gift Small Task 1 flow.
/// It uses synthetic sample data and never connects to LIVE or auto-print.
class PrinterTask1DebugScreen extends StatefulWidget {
  const PrinterTask1DebugScreen({super.key});

  @override
  State<PrinterTask1DebugScreen> createState() =>
      _PrinterTask1DebugScreenState();
}

class _PrinterTask1DebugScreenState extends State<PrinterTask1DebugScreen> {
  RuntimeAssetArchive? _archive;
  PrinterStageImages? _images;
  PrinterArtworkComposer? _composer;
  PrinterTask1MotionPlan? _plan;
  PrinterStageFrameResolver? _resolveFrame;
  ui.Image? _artwork;
  ui.Image? _movingSheetLayer;

  List<SyntheticPrintJob> _jobs = const [];
  List<PrintMotionProfile> _profiles = const [];
  Set<int> _completedSlots = <int>{};
  int _capacity = 4;
  int _currentJobIndex = 0;
  bool _loading = true;
  bool _busy = false;
  bool _runActive = false;
  bool _awaitingNextEvent = false;
  bool _runFinished = false;
  String? _loadError;
  String _phaseLabel = 'Siaga';

  SyntheticPrintJob? get _currentJob =>
      _jobs.isEmpty ? null : _jobs[_currentJobIndex];

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final archive = await RuntimeAssetArchive.load();
      final images = await PrinterStageImages.load(archive);
      if (!mounted) {
        images.dispose();
        return;
      }
      setState(() {
        _archive = archive;
        _images = images;
        _composer = PrinterArtworkComposer(archive);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _artwork?.dispose();
    _movingSheetLayer?.dispose();
    _images?.dispose();
    super.dispose();
  }

  Future<void> _startScenario() async {
    final archive = _archive;
    final composer = _composer;
    final images = _images;
    if (_busy || archive == null || composer == null || images == null) return;

    final oldArtwork = _artwork;
    final oldMovingSheet = _movingSheetLayer;
    setState(() {
      _busy = true;
      _runActive = false;
      _awaitingNextEvent = false;
      _runFinished = false;
      _loadError = null;
      _plan = null;
      _resolveFrame = null;
      _jobs = const [];
      _profiles = const [];
      _currentJobIndex = 0;
      _phaseLabel = 'Menyiapkan lembar...';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      oldArtwork?.dispose();
      oldMovingSheet?.dispose();
    });

    ui.Image? artwork;
    ui.Image? movingSheet;
    try {
      final random = math.Random.secure();
      final sheetTemplateId = _sheetTemplateForCapacity(_capacity, random);
      final cardTemplates = List<String>.generate(_capacity, (index) {
        if (index == 0 || random.nextInt(4) == 0) {
          return '01_free_classic';
        }
        return random.nextBool() ? '02_small_rose' : '03_small_ribbon';
      }, growable: false);

      final displayNames = <String>[
        'Yoga',
        'Dina',
        'Rani',
        'Bima',
        'Alya',
        'Dimas',
      ];
      final cards = <PrinterCardArtworkInput>[];
      for (var index = 0; index < _capacity; index++) {
        cards.add(
          PrinterCardArtworkInput(
            templateId: cardTemplates[index],
            avatarBytes: await _sampleAvatarBytes(index),
            displayName: displayNames[index],
          ),
        );
      }

      artwork = await composer.prepareFreeSmallSheet(
        sheetTemplateId: sheetTemplateId,
        cards: cards,
      );

      final order = List<int>.generate(_capacity, (index) => index + 1);
      order.shuffle(random);
      final plan = PrinterTask1MotionPlan.fromAssets(
        archive: archive,
        sheetTemplateId: sheetTemplateId,
        cardTemplatesByPhysicalSlot: cardTemplates,
        orderedSlots: order,
      );
      movingSheet = await _prepareMovingSheet(images.blankPaper!, artwork);

      final jobs = <SyntheticPrintJob>[];
      final profiles = <PrintMotionProfile>[];
      for (var index = 0; index < order.length; index++) {
        final slot = order[index];
        final templateId = cardTemplates[slot - 1];
        final isFree = templateId == '01_free_classic';
        final finalCard = index == order.length - 1;
        jobs.add(
          SyntheticPrintJob(
            id: 'task1-debug-$index',
            kind: isFree
                ? SyntheticPrintJobKind.free
                : SyntheticPrintJobKind.gift,
            templateId: templateId,
            giftTier: isFree ? null : GiftTier.small,
            slotNumber: slot,
            previousSlotNumber: index == 0 ? null : order[index - 1],
            sheetTemplateId: sheetTemplateId,
            isFinalCard: finalCard,
          ),
        );
        profiles.add(
          plan.profileFor(orderIndex: index, isFinalCard: finalCard),
        );
      }

      final completedSlots = <int>{};
      final resolver = PrinterTask1FrameResolver(
        plan: plan,
        artwork: artwork,
        movingSheetLayer: movingSheet,
        completedSlots: completedSlots,
      );
      final resolverCallback = (
        SyntheticPrintJob job,
        PrintTimelineFrame frame,
      ) => resolver(job, frame);

      if (!mounted) {
        artwork.dispose();
        movingSheet.dispose();
        return;
      }
      setState(() {
        _artwork = artwork;
        _movingSheetLayer = movingSheet;
        _plan = plan;
        _resolveFrame = resolverCallback;
        _jobs = List<SyntheticPrintJob>.unmodifiable(jobs);
        _profiles = List<PrintMotionProfile>.unmodifiable(profiles);
        _completedSlots = completedSlots;
        _currentJobIndex = 0;
        _phaseLabel = 'Mulai kartu 1';
        _busy = false;
        _runActive = true;
      });
    } catch (error) {
      artwork?.dispose();
      movingSheet?.dispose();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _runActive = false;
        _loadError = 'Persiapan Task 1 gagal: $error';
      });
    }
  }

  String _sheetTemplateForCapacity(int capacity, math.Random random) {
    final choices = switch (capacity) {
      4 => const ['T1', 'T2'],
      5 => const ['T3', 'T4'],
      _ => const ['T5', 'T6'],
    };
    return choices[random.nextInt(2)];
  }

  Future<Uint8List> _sampleAvatarBytes(int variant) async {
    const backgrounds = <int>[
      0xFFDAE8EE,
      0xFFEEDFD7,
      0xFFE6E6D2,
      0xFFD8E4D9,
      0xFFE7DDF0,
      0xFFE8E0C9,
    ];
    const hairColors = <int>[
      0xFF263C48,
      0xFF4A3028,
      0xFF292B35,
      0xFF493B32,
      0xFF3D2A43,
      0xFF41332A,
    ];
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final background = ui.Color(backgrounds[variant % backgrounds.length]);
    canvas.drawRect(
      const ui.Rect.fromLTWH(0, 0, 512, 512),
      ui.Paint()
        ..shader = ui.Gradient.linear(
          const ui.Offset(0, 0),
          const ui.Offset(512, 512),
          [background, background.withValues(alpha: 0.75)],
        ),
    );
    canvas.drawOval(
      const ui.Rect.fromLTWH(78, 300, 356, 280),
      ui.Paint()..color = const ui.Color(0xFF315B70),
    );
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(
        const ui.Rect.fromLTWH(218, 260, 76, 112),
        const ui.Radius.circular(22),
      ),
      ui.Paint()..color = const ui.Color(0xFFB97855),
    );
    canvas.drawCircle(
      const ui.Offset(256, 205),
      116,
      ui.Paint()..color = const ui.Color(0xFFD39A75),
    );
    final hair = ui.Path()
      ..moveTo(141, 211)
      ..cubicTo(122, 72, 388, 61, 375, 215)
      ..cubicTo(337, 158, 291, 137, 250, 146)
      ..cubicTo(207, 151, 168, 173, 141, 211)
      ..close();
    canvas.drawPath(
      hair,
      ui.Paint()..color = ui.Color(hairColors[variant % hairColors.length]),
    );
    canvas.drawOval(
      const ui.Rect.fromLTWH(195, 216, 25, 12),
      ui.Paint()..color = const ui.Color(0xFF26313A),
    );
    canvas.drawOval(
      const ui.Rect.fromLTWH(292, 216, 25, 12),
      ui.Paint()..color = const ui.Color(0xFF26313A),
    );
    canvas.drawArc(
      const ui.Rect.fromLTWH(224, 247, 64, 42),
      0.15,
      2.8,
      false,
      ui.Paint()
        ..color = const ui.Color(0xFF874F43)
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(512, 512);
    picture.dispose();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw StateError('Sample avatar could not be encoded.');
      }
      return Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  }

  Future<ui.Image> _prepareMovingSheet(
    ui.Image blankPaper,
    ui.Image artwork,
  ) async {
    const bounds = ui.Rect.fromLTWH(0, 0, 1536, 1536);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImageRect(
      blankPaper,
      bounds,
      bounds,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
    canvas.drawImageRect(
      artwork,
      bounds,
      bounds,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(1536, 1536);
    } finally {
      picture.dispose();
    }
  }

  void _handlePhaseStarted(PrinterMotionPhase phase) {
    if (!mounted) return;
    setState(() => _phaseLabel = _phaseDescription(phase));
  }

  void _handleJobCompleted() {
    if (!mounted || _jobs.isEmpty) return;
    final completedJob = _jobs[_currentJobIndex];
    if (_currentJobIndex < _jobs.length - 1) {
      _completedSlots.add(completedJob.slotNumber!);
      setState(() {
        _awaitingNextEvent = true;
        _phaseLabel = 'Kartu selesai — menunggu event berikutnya';
      });
    } else {
      setState(() {
        _runFinished = true;
        _phaseLabel = 'Selesai — kartu diam di curl';
      });
    }
  }

  void _dispatchNextEvent() {
    if (!mounted || !_awaitingNextEvent || _currentJobIndex >= _jobs.length - 1) {
      return;
    }
    setState(() {
      _currentJobIndex++;
      _awaitingNextEvent = false;
      _phaseLabel = 'Event berikutnya diterima';
    });
  }

  String _phaseDescription(PrinterMotionPhase phase) {
    switch (phase) {
      case PrinterMotionPhase.moveToPhotoStart:
        return 'Menuju awal foto';
      case PrinterMotionPhase.photoSweep:
        return 'Cetak foto — sapuan zig-zag aktif';
      case PrinterMotionPhase.photoTurnaround:
        return 'Turun ke sapuan berikutnya';
      case PrinterMotionPhase.moveToNameStart:
        return 'Menuju nama';
      case PrinterMotionPhase.nameWrite:
        return 'Cetak nama';
      case PrinterMotionPhase.moveToFrameStart:
        return 'Menuju bingkai';
      case PrinterMotionPhase.frameWrite:
        return 'Cetak bingkai';
      case PrinterMotionPhase.returnToStandby:
        return 'Kembali ke posisi standby';
      case PrinterMotionPhase.paperFeed:
        return 'Feed kertas dan kartu ke curl';
      default:
        return phase.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    final currentJob = _currentJob;
    final currentProfile = _profiles.isEmpty
        ? null
        : _profiles[_currentJobIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('PFP Printer — Task 1 Debug'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(_loadError!),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _capacityButton(4),
                          const SizedBox(width: 8),
                          _capacityButton(5),
                          const SizedBox(width: 8),
                          _capacityButton(6),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: images == null
                              ? const SizedBox.shrink()
                              : _runActive &&
                                      currentJob != null &&
                                      currentProfile != null &&
                                      _resolveFrame != null
                                  ? PrinterEngineCanvas(
                                      images: images,
                                      job: currentJob,
                                      profile: currentProfile,
                                      resolveFrame: _resolveFrame!,
                                      onPhaseStarted: _handlePhaseStarted,
                                      onCompleted: _handleJobCompleted,
                                    )
                                  : PrinterStage(images: images),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Mode uji debug • foto dan nama hanya data contoh • LIVE tidak digunakan',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _runActive && currentJob != null
                                ? 'Lembar ' +
                                    (currentJob.sheetTemplateId ?? '-') +
                                    ' • kartu ' +
                                    (_currentJobIndex + 1).toString() +
                                    '/' +
                                    _jobs.length.toString() +
                                    ' • slot ' +
                                    currentJob.slotNumber.toString()
                                : _runFinished
                                    ? 'Urutan slot: ' +
                                        (_plan?.orderedSlots.join(' → ') ?? '-')
                                    : 'Pilih kapasitas lalu jalankan simulasi Task 1',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _phaseLabel,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _busy ||
                                      _loading ||
                                      (_runActive &&
                                          !_awaitingNextEvent &&
                                          !_runFinished)
                                  ? null
                                  : _awaitingNextEvent
                                      ? _dispatchNextEvent
                                      : _startScenario,
                              child: Text(
                                _busy
                                    ? 'Menyiapkan...'
                                    : _awaitingNextEvent
                                        ? 'Kirim event berikutnya'
                                        : _runFinished
                                            ? 'Ulangi lembar'
                                            : _runActive
                                                ? 'Sedang mencetak...'
                                                : 'Mulai cetak Task 1',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _capacityButton(int value) {
    return ChoiceChip(
      label: Text('$value kartu'),
      selected: _capacity == value,
      onSelected: _busy || (_runActive && !_runFinished)
          ? null
          : (_) => setState(() => _capacity = value),
    );
  }
}
