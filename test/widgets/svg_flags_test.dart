import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_globe_picker/flutter_globe_picker.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('both opt-in SVG shapes are shipped for every country', () {
    for (final country in GlobeData.countries) {
      for (final aspect in GlobeFlagAspect.values) {
        expect(
          File('lib/${country.flagAssetPath(aspect)}').existsSync(),
          isTrue,
          reason: '${country.alpha2Code} ${aspect.folder}',
        );
      }
    }
  });

  testWidgets('every opt-in SVG flag parses with flutter_svg', (tester) async {
    final files = Directory('lib/assets/flags')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.svg'))
        .toList();
    expect(files.length, greaterThan(500));
    await tester.runAsync(() async {
      for (final file in files) {
        final info = await vg.loadPicture(
          SvgStringLoader(file.readAsStringSync()),
          null,
        );
        expect(info.size.isEmpty, isFalse, reason: file.path);
        info.picture.dispose();
      }
    });
  });

  test(
    'default asset manifest includes the catalogues without SVG flags',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets();
      expect(
        assets,
        containsAll([
          'assets/globe_data.json',
          'assets/globe_translations.json',
        ]),
      );
      expect(assets.where((key) => key.contains('assets/flags/')), isEmpty);
    },
  );
}
