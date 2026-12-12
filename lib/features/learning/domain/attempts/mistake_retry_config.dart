/// Налаштування повтору завдань, у яких були помилки.
class MistakeRetryConfig {
  const MistakeRetryConfig({this.maxRounds})
    : assert(maxRounds == null || maxRounds > 0);

  /// Максимальна кількість повторів одного завдання.
  /// null — повторюємо, доки не буде жодної помилки.
  final int? maxRounds;
}
