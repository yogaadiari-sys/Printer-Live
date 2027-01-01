import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pfp_printer/pfp_printer.dart';

import 'settings_repository.dart';

class QueueSettingsScreen extends StatefulWidget {
  const QueueSettingsScreen({super.key, required this.repository});

  final AppSettingsRepository repository;

  @override
  State<QueueSettingsScreen> createState() => _QueueSettingsScreenState();
}

class _QueueSettingsScreenState extends State<QueueSettingsScreen> {
  static const _freeKinds = [
    LiveActivityKind.join,
    LiveActivityKind.follow,
    LiveActivityKind.share,
    LiveActivityKind.comment,
    LiveActivityKind.like,
  ];

  final _formKey = GlobalKey<FormState>();
  final _maxWaitingController = TextEditingController();
  final _maxFreeController = TextEditingController();
  final _giftReserveController = TextEditingController();

  FreeActivitySettings _freeSettings = const FreeActivitySettings();
  bool _loading = true;
  bool _saving = false;
  bool _savingFreeSettings = false;
  String? _loadError;
  String? _formError;
  String? _freeSettingsError;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _maxWaitingController.dispose();
    _maxFreeController.dispose();
    _giftReserveController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final queueSettings =
          await widget.repository.getPrintQueueSettings();
      final freeSettings = await widget.repository.getFreeEventSettings();
      if (!mounted) return;
      setState(() {
        _maxWaitingController.text = queueSettings.maxWaitingJobs.toString();
        _maxFreeController.text = queueSettings.maxFreeWaitingJobs.toString();
        _giftReserveController.text =
            queueSettings.reservedPaidGiftJobs.toString();
        _freeSettings = freeSettings;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Pengaturan tidak dapat dibaca dari database.';
      });
    }
  }

  String? _validateNumber(String? value, {required bool allowZero}) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < (allowZero ? 0 : 1)) {
      return allowZero
          ? 'Masukkan bilangan bulat 0 atau lebih.'
          : 'Masukkan bilangan bulat minimal 1.';
    }
    return null;
  }

  Future<void> _setFreeActivityEnabled(
    LiveActivityKind kind,
    bool enabled,
  ) async {
    final previous = _freeSettings;
    setState(() {
      _freeSettings = previous.withCategory(kind, enabled);
      _savingFreeSettings = true;
      _freeSettingsError = null;
    });

    try {
      await widget.repository.setFreeEventEnabled(kind, enabled);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _freeSettings = previous;
        _freeSettingsError =
            'Pengaturan Free gagal disimpan. Perubahan dikembalikan.';
      });
    } finally {
      if (mounted) {
        setState(() => _savingFreeSettings = false);
      }
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final settings = PrintQueueSettings(
      maxWaitingJobs: int.parse(_maxWaitingController.text.trim()),
      maxFreeWaitingJobs: int.parse(_maxFreeController.text.trim()),
      reservedPaidGiftJobs: int.parse(_giftReserveController.text.trim()),
    );

    try {
      settings.validate();
    } on ArgumentError {
      setState(() {
        _formError =
            'Batas Free ditambah cadangan Gift tidak boleh melebihi batas total.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      await widget.repository.setPrintQueueSettings(settings);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan antrean berhasil disimpan.')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _formError = 'Pengaturan gagal disimpan. Coba kembali.';
      });
    }
  }

  String _freeActivityTitle(LiveActivityKind kind) {
    switch (kind) {
      case LiveActivityKind.join:
        return 'Join';
      case LiveActivityKind.follow:
        return 'Follow';
      case LiveActivityKind.share:
        return 'Share';
      case LiveActivityKind.comment:
        return 'Comment';
      case LiveActivityKind.like:
        return 'Like';
    }
  }

  String _freeActivityDescription(LiveActivityKind kind) {
    switch (kind) {
      case LiveActivityKind.join:
        return 'Cetak satu kartu saat penonton bergabung ke LIVE.';
      case LiveActivityKind.follow:
        return 'Cetak satu kartu saat penonton mengikuti akun.';
      case LiveActivityKind.share:
        return 'Cetak satu kartu saat penonton membagikan LIVE.';
      case LiveActivityKind.comment:
        return 'Cetak satu kartu saat penonton mengirim komentar.';
      case LiveActivityKind.like:
        return 'Cetak satu kartu setiap total Like mencapai kelipatan 100.';
    }
  }

  Widget _freeActivitySwitch(LiveActivityKind kind) {
    return SwitchListTile(
      key: ValueKey<String>('freeSetting-${kind.name}'),
      title: Text(_freeActivityTitle(kind)),
      subtitle: Text(_freeActivityDescription(kind)),
      value: _freeSettings.isEnabled(kind),
      onChanged: _savingFreeSettings
          ? null
          : (enabled) => _setFreeActivityEnabled(kind, enabled),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _numberField({
    required String keyName,
    required String label,
    required String helper,
    required TextEditingController controller,
    required bool allowZero,
  }) {
    return TextFormField(
      key: ValueKey<String>(keyName),
      controller: controller,
      enabled: !_saving,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: false,
        signed: false,
      ),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) => _validateNumber(value, allowZero: allowZero),
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        suffixText: 'job',
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_loadError!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _loadSettings,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Aktivitas LIVE yang dapat menghasilkan kartu Free.',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      for (final kind in _freeKinds) _freeActivitySwitch(kind),
                      if (_freeSettingsError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _freeSettingsError!,
                          key: const ValueKey<String>('freeSettingsError'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const Divider(height: 32),
                      const Text(
                        'Kapasitas antrean cetak',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      _numberField(
                        keyName: 'maxWaitingJobs',
                        label: 'Maksimum seluruh antrean',
                        helper: 'Default: 1.000 job.',
                        controller: _maxWaitingController,
                        allowZero: false,
                      ),
                      const SizedBox(height: 16),
                      _numberField(
                        keyName: 'maxFreeWaitingJobs',
                        label: 'Maksimum antrean Free/Like',
                        helper: 'Free tidak boleh memakai ruang cadangan Gift.',
                        controller: _maxFreeController,
                        allowZero: true,
                      ),
                      const SizedBox(height: 16),
                      _numberField(
                        keyName: 'reservedPaidGiftJobs',
                        label: 'Cadangan minimum untuk Gift berbayar',
                        helper:
                            'Ruang ini tetap tersedia bagi Gift saat antrean Free penuh.',
                        controller: _giftReserveController,
                        allowZero: true,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Job yang sedang dicetak tidak dihitung. Batas Free + '
                        'cadangan Gift harus sama dengan atau lebih kecil dari '
                        'batas seluruh antrean. Gift dapat memakai kapasitas '
                        'lain yang masih kosong.',
                      ),
                      if (_formError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _formError!,
                          key: const ValueKey<String>('queueSettingsError'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        key: const ValueKey<String>('saveQueueSettings'),
                        onPressed: _saving ? null : _saveSettings,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _saving ? 'Menyimpan...' : 'Simpan pengaturan',
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
