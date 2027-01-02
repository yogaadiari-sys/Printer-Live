import 'package:flutter_test/flutter_test.dart';
import 'package:pfp_printer_app/engine/printer_paper_surface_grid.dart';
import 'package:pfp_printer_app/engine/printer_stage.dart';
import 'package:pfp_printer_app/engine/runtime_asset_archive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'official background yields two cached local-space paper maps',
    () async {
      final archive = await RuntimeAssetArchive.load();
      final images = await PrinterStageImages.load(archive);
      try {
        expect(images.background.width, 1536);
        expect(images.background.height, 1536);
        final base = images.paperBaseTexture;
        final illumination = images.paperIlluminationTexture;
        expect(base, isNotNull);
        expect(illumination, isNotNull);
        final baseTexture = base!;
        final illuminationTexture = illumination!;
        expect(baseTexture.width, 1536);
        expect(
          baseTexture.height,
          PrinterPaperSurfaceGrid.materialHeight,
        );
        expect(illuminationTexture.width, 1536);
        expect(
          illuminationTexture.height,
          PrinterPaperSurfaceGrid.materialHeight,
        );
        expect(PrinterPaperSurfaceGrid.surfaceVertices, isNotNull);
        expect(PrinterPaperSurfaceGrid.unwrapVertices, isNotNull);
      } finally {
        images.dispose();
      }
    },
  );
}
