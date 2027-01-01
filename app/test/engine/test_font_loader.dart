import 'package:flutter/services.dart';

/// Loads the exact variable-font assets bundled by the app for raster tests.
Future<void> loadPrinterTestFonts() async {
  final roboto = FontLoader('Roboto')
    ..addFont(rootBundle.load('assets/fonts/roboto/Roboto[wdth,wght].ttf'))
    ..addFont(
      rootBundle.load('assets/fonts/roboto/Roboto-Italic[wdth,wght].ttf'),
    );
  await roboto.load();

  final robotoSerif = FontLoader('Roboto Serif')
    ..addFont(
      rootBundle.load(
        'assets/fonts/roboto_serif/RobotoSerif[GRAD,opsz,wdth,wght].ttf',
      ),
    )
    ..addFont(
      rootBundle.load(
        'assets/fonts/roboto_serif/RobotoSerif-Italic[GRAD,opsz,wdth,wght].ttf',
      ),
    );
  await robotoSerif.load();
}
