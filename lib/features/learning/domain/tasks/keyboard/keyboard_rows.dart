import 'package:school_tasks/features/learning/domain/word_content/language.dart';

enum KeyboardRow { top, home, bottom }

/// Літери рядів клавіатури (нижній регістр) для вибору літер у темі.
abstract final class KeyboardRows {
  static const Map<Language, Map<KeyboardRow, String>> _rows = {
    Language.uk: {
      KeyboardRow.top: 'йцукенгшщзхї',
      KeyboardRow.home: 'фівапролджє',
      KeyboardRow.bottom: 'ячсмитьбю',
    },
    Language.en: {
      KeyboardRow.top: 'qwertyuiop',
      KeyboardRow.home: 'asdfghjkl',
      KeyboardRow.bottom: 'zxcvbnm',
    },
    Language.tr: {
      KeyboardRow.top: 'qwertyuıopğü',
      KeyboardRow.home: 'asdfghjklşi',
      KeyboardRow.bottom: 'zxcvbnmöç',
    },
  };

  /// Літери одного ряду.
  static List<String> row(Language language, KeyboardRow row) {
    return _rows[language]![row]!.split('');
  }

  /// Літери кількох рядів у порядку top, home, bottom.
  static List<String> rows(Language language, Set<KeyboardRow> rows) {
    return [
      for (final r in KeyboardRow.values)
        if (rows.contains(r)) ...row(language, r),
    ];
  }
}
