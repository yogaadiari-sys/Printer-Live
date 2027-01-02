import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('loads the 32-entry runtime archive and V3 mapping', () async {
    final archive = await RuntimeAssetArchive.load();
    expect(archive.fileCount, 32);
    expect(
      archive.readJson(
        'layout/mapping/PFP_NewPaper_Layout_Mapping_Revision_v3.json',
      )['revision'],
      'v3',
    );
    final images = await PrinterStageImages.load(archive);
    expect(images.background.width, 1536);
    expect(images.background.height, 1536);
    expect(images.crossbar.width, 1490);
    images.dispose();
  });
}
