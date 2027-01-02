import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads the approved 32-entry runtime archive and layout JSON', () async {
    final archive = await RuntimeAssetArchive.load();

    expect(archive.fileCount, 34);
    expect(
      archive.readJson(
        'layout/mapping/PFP_NewPaper_Layout_Mapping_Revision_v3.json',
      )['revision'],
      'v3',
    );
    expect(
      archive.readJson(
        'layout/master/04_large_spotlight.layout.json',
      )['canvas']['width'],
      1640,
    );
  });

  test('decodes the static background and all four mechanism images', () async {
    final archive = await RuntimeAssetArchive.load();
    final images = await PrinterStageImages.load(archive);

    expect(images.environmentWithoutPaper.width, 1536);
    expect(images.environmentWithoutPaper.height, 1536);
    expect(images.paperTexture.width, 1536);
    expect(images.paperTexture.height, 1536);
    expect(images.crossbar.width, 1490);
    expect(images.leftSlider.width, 252);
    expect(images.rightSlider.width, 253);
    expect(images.printHead.width, 476);

    images.dispose();
  });
}
