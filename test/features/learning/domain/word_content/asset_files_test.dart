import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/word_content/asset_audit.dart';
import 'package:school_tasks/features/learning/domain/word_content/image_meta.dart';
import 'package:school_tasks/features/learning/domain/word_content/image_meta.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Set<String> files;

  setUpAll(() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    files = manifest.listAssets().toSet();
  });

  test('зображення банків слів існують і є в таблиці', () {
    final problems = <String>{
      for (final bank in [ukWordBank, ukEnTrWordBank, enWordBank])
        ...AssetAudit.wordImages(
          bank: bank,
          availableFiles: files,
          imageMeta: const ImageMetaTable(generatedImageMeta),
        ),
    };

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('шляхи ресурсів у коді ведуть на наявні файли', () {
    final problems = <String>[];

    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;

      for (final path in AssetAudit.literalPaths(file.readAsStringSync())) {
        if (files.contains(path)) continue;

        problems.add(
          '${file.path}: ${AssetAudit.describeMissing(path, files)}',
        );
      }
    }

    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
