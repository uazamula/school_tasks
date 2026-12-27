import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/word_content/asset_audit.dart';
import 'package:school_tasks/features/learning/domain/word_content/image_meta.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_bank.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_builder.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_concept.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_entry.dart';

void main() {
  test('бере шляхи з лапок, а коментарі та інтерполяцію пропускає', () {
    const source = '''
      ImageContent('assets/images/a.png');
      // 'assets/images/comment.png'
      final b = "assets/audio/b.mp3";
      final c = 'assets/images/\$name.png';
    ''';

    expect(AssetAudit.literalPaths(source), {
      'assets/images/a.png',
      'assets/audio/b.mp3',
    });
  });

  test('підказує файл з іншим регістром', () {
    final text = AssetAudit.describeMissing('assets/images/Cat.png', {
      'assets/images/cat.png',
    });

    expect(text, contains('є схожий: assets/images/cat.png'));
  });

  test('знаходить відсутній файл і відсутній запис у таблиці', () {
    final bank = WordBank([
      for (final id in ['ok', 'nofile', 'nometa'])
        WordRecord(
          concept: WordConcept(id: id, image: 'assets/images/$id.png'),
          entries: [WordEntry(language: Language.uk, word: id)],
        ),
    ]);

    final problems = AssetAudit.wordImages(
      bank: bank,
      availableFiles: {'assets/images/ok.png', 'assets/images/nometa.png'},
      imageMeta: const ImageMetaTable({
        'assets/images/ok.png': ImageMeta(10, 10),
      }),
    );

    expect(problems.length, 2);
    expect(problems[0], startsWith('nofile:'));
    expect(problems[1], startsWith('nometa:'));
  });
}
