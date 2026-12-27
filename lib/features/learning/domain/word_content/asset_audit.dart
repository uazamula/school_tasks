import 'image_meta.dart';
import 'word_bank.dart';

/// Перевірка посилань на ресурси. Чиста логіка.
abstract final class AssetAudit {
  static final RegExp _assetLiteral = RegExp(
    r'''['"](assets/[^'"$\n]+\.[A-Za-z0-9]+)['"]''',
  );

  /// Шляхи ресурсів, записані в коді рядками. Коментарі та рядки
  /// з інтерполяцією пропускаються.
  static Set<String> literalPaths(String source) => {
    for (final line in source.split('\n'))
      if (!line.trimLeft().startsWith('//'))
        for (final match in _assetLiteral.allMatches(line)) match.group(1)!,
  };

  /// Опис відсутнього файлу з підказкою, якщо є файл із такою ж назвою.
  static String describeMissing(String path, Set<String> availableFiles) {
    final name = path.split('/').last.toLowerCase();
    final similar = [
      for (final file in availableFiles)
        if (file.split('/').last.toLowerCase() == name) file,
    ];

    return similar.isEmpty
        ? 'файл не знайдено: $path'
        : 'файл не знайдено: $path (є схожий: ${similar.join(', ')})';
  }

  /// Проблеми зображень банку слів.
  static List<String> wordImages({
    required WordBank bank,
    required Set<String> availableFiles,
    required ImageMetaTable imageMeta,
  }) {
    final problems = <String>[];

    for (final concept in bank.concepts) {
      if (!concept.hasImage) continue;

      final path = concept.image!.trim();

      if (!availableFiles.contains(path)) {
        problems.add('${concept.id}: ${describeMissing(path, availableFiles)}');
      } else if (imageMeta.of(path) == null) {
        problems.add('${concept.id}: немає в таблиці розмірів: $path');
      }
    }

    return problems;
  }
}
