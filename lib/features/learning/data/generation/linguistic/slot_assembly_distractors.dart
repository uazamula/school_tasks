import '../../../domain/word_content/wildcard_pattern.dart';

/// Відбір кандидатів у дистрактори.
abstract final class SlotAssemblyDistractors {
  /// [pool]: нормалізований склад → склад з озвучкою.
  ///
  /// З [matchLength] довжина береться зі складів слова, що відповідають
  /// [pattern]; якщо таких немає або маски немає, то з усіх складів.
  static List<MapEntry<String, String>> candidates({
    required Set<String> correctKeys,
    required Map<String, String> pool,
    required bool matchLength,
    String? pattern,
  }) {
    final masked = pattern == null
        ? const <String>[]
        : [
            for (final key in correctKeys)
              if (WildcardPattern.matches(key, pattern)) key,
          ];

    final lengths = {
      for (final key in masked.isEmpty ? correctKeys : masked) key.runes.length,
    };

    return [
      for (final entry in pool.entries)
        if (!correctKeys.contains(entry.key) &&
            (!matchLength || lengths.contains(entry.key.runes.length)))
          entry,
    ];
  }
}
