/// Цифри й розділові знаки для вибору цілей у темі.
///
/// У набір входять лише символи, які є на звичайних розкладках uk/en/tr.
/// Символи \ / [ ] { } < > | @ # $ ^ & _ ~ " та апостроф залежать від ОС і
/// розкладки (інколи потрібен AltGr), тому їх треба вказувати явно
/// й лише після перевірки на потрібних пристроях.
abstract final class KeyboardSymbols {
  static const String _digits = '0123456789';
  static const String _punctuation = '.,!*?-';

  static List<String> get digits => _digits.split('');

  static List<String> get punctuation => _punctuation.split('');
}
