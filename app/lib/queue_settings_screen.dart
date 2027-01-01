import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pfp_printer/pfp_printer.dart';

class QueueSettingsScreen extends StatefulWidget {
  const QueueSettingsScreen({super.key, required this.store});

  final SqliteGiftEventStore store;

  @override
  State<QueueSettingsScreen> createState() => _QueueSettingsScreenState();
}

class _QueueSettingsScreenState extends State<QueueSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _maxWaitingController = TextEditingController();
  final _maxFreeController = TextEditingController();
  final _giftReserveController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  String? _formError;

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
      final settings = await widget.store.getPrintQueueSettings();
      if (!mounted) return;
      setState(() {
        _maxWaitingController.text = settings.maxWaitingJobs.toString();
        _maxFreeController.text = settings.maxFreeWaitingJobs.toString();
        _giftReserveController.text = settings.reservedPaidGiftJobs.toString();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Pengaturan antrean tidak dapat dibaca dari database.';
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
      await widget.store.setPrintQueueSettings(settings);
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
      appBar: AppBar(title: const Text('Pengaturan antrean')),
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
                        'Batas pekerjaan yang menunggu giliran cetak.',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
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
                        helper: 'Ruang ini tetap tersedia bagi Gift saat antrean Free penuh.',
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
