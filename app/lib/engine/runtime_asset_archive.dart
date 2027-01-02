import 'dart:convert';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';

/// Reads the approved runtime archive once. Images are decoded only on demand.
class RuntimeAssetArchive {
  RuntimeAssetArchive._(this._files);

  static const bundlePath = 'assets/pfp_m2_runtime_assets_bundle.zip';

  final Map<String, Uint8List> _files;

  int get fileCount => _files.length;

  static Future<RuntimeAssetArchive> load({AssetBundle? bundle}) async {
    final data = await (bundle ?? rootBundle).load(bundlePath);
    final source = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final archive = ZipDecoder().decodeBytes(source, verify: true);
    final files = <String, Uint8List>{};

    for (final entry in archive.files) {
      if (!entry.isFile) continue;
      final bytes = entry.readBytes();
      if (bytes == null) {
        throw FormatException('Unreadable runtime asset: ${entry.name}');
      }
      files[entry.name] = Uint8List.fromList(bytes);
    }

    final result = RuntimeAssetArchive._(
      Map<String, Uint8List>.unmodifiable(files),
    );
    result._validate();
    return result;
  }

  Uint8List readBytes(String path) {
    final data = _files[path];
    if (data == null) throw StateError('Missing runtime asset: $path');
    return Uint8List.fromList(data);
  }

  Map<String, dynamic> readJson(String path) {
    final value = jsonDecode(utf8.decode(readBytes(path)));
    if (value is! Map<String, dynamic>) {
      throw FormatException('Expected JSON object: $path');
    }
    return value;
  }

  Future<ui.Image> decodeImage(String path) async {
    final codec = await ui.instantiateImageCodec(readBytes(path));
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  void _validate() {
    const required = <String>[
      'background/PFP_Printer_Static_Background_With_Paper.png',
      'background/PFP_Printer_Environment_No_Paper.png',
      'background/PFP_Printer_Paper_Texture.png',
      'mechanism/01_crossbar.png',
      'mechanism/02_slider_left.png',
      'mechanism/03_slider_right.png',
      'mechanism/04_print_head.png',
      'layout/mapping/PFP_NewPaper_Layout_Mapping_Revision_v3.json',
      'layout/master/01_free_classic.layout.json',
      'layout/master/02_small_rose.layout.json',
      'layout/master/03_small_ribbon.layout.json',
      'layout/master/04_large_spotlight.layout.json',
      'layout/master/05_large_comet.layout.json',
      'layout/master/06_very_large_emerald.layout.json',
      'layout/master/07_very_large_diamond.layout.json',
      'layout/master/08_super_ruby_crown.layout.json',
      'layout/master/09_super_ruby_flourish.layout.json',
      'layout/master/10_dedication_large.layout.json',
      'layout/master/11_dedication_very_large.layout.json',
      'layout/master/12_dedication_super.layout.json',
    ];
    for (final path in required) {
      if (!_files.containsKey(path)) {
        throw FormatException('Runtime bundle is missing $path');
      }
    }
    if (_files.length != 34) {
      throw FormatException('Unexpected runtime bundle size: ${_files.length}');
    }
  }
}
