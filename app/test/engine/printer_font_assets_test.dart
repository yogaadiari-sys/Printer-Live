import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads the pinned licensed Roboto variable font assets', () async {
    const paths = <String>[
      'assets/fonts/roboto/Roboto[wdth,wght].ttf',
      'assets/fonts/roboto/Roboto-Italic[wdth,wght].ttf',
      'assets/fonts/roboto_serif/RobotoSerif[GRAD,opsz,wdth,wght].ttf',
      'assets/fonts/roboto_serif/RobotoSerif-Italic[GRAD,opsz,wdth,wght].ttf',
      'assets/fonts/roboto/OFL.txt',
      'assets/fonts/roboto_serif/OFL.txt',
    ];

    for (final path in paths) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(1000), reason: path);
    }
  });
}
