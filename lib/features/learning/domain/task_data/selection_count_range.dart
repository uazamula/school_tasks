/// Діапазон кількості правильних варіантів серед [optionCount] варіантів.
/// Від «жодного правильного» (minCorrect = 0) до «усі правильні»
/// (maxCorrect = optionCount).
class SelectionCountRange {
  const SelectionCountRange({
    required this.optionCount,
    this.minCorrect = 1,
    int? maxCorrect,
    this.edgeCaseWeight = 0.4,
  }) : maxCorrect = maxCorrect ?? optionCount - 1,
       assert(optionCount >= 2),
       assert(minCorrect >= 0),
       assert(minCorrect <= (maxCorrect ?? optionCount - 1)),
       assert((maxCorrect ?? optionCount - 1) <= optionCount),
       assert(edgeCaseWeight > 0);

  /// Скільки варіантів показується.
  final int optionCount;

  final int minCorrect;
  final int maxCorrect;

  /// Відносна вага крайніх випадків («жодного» і «усі») порівняно
  /// із середніми (вага 1). Менше значення робить їх рідшими.
  final double edgeCaseWeight;

  /// Порожня відповідь може бути правильною.
  bool get allowsEmpty => minCorrect == 0;

  /// Рівно один правильний варіант: звичайний одиночний вибір.
  bool get isSingle => minCorrect == 1 && maxCorrect == 1;
}
