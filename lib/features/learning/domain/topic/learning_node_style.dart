enum TileTone { blue, green, orange, purple, pink, teal }

/// Оформлення вузла. Незадані поля успадковуються від батьківського.
class LearningNodeStyle {
  const LearningNodeStyle({this.tileTone, this.resultTone});

  /// Тон усієї плитки.
  final TileTone? tileTone;

  /// Тон лівого блоку з результатом.
  final TileTone? resultTone;

  LearningNodeStyle inheritFrom(LearningNodeStyle parent) => LearningNodeStyle(
    tileTone: tileTone ?? parent.tileTone,
    resultTone: resultTone ?? parent.resultTone,
  );
}
