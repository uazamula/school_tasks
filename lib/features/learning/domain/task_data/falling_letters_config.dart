class FallingLettersConfig {
  const FallingLettersConfig({
    this.speed = 1.5,
    this.spacing = 2.5,
    this.startDelay = const Duration(milliseconds: 800),
    this.bubbleSize = 56,
    this.bubbleFontSizeFactor = 1.5,
  }) : assert(speed > 0),
       assert(spacing > 1);

  /// Швидкість падіння в висотах бульбашки за секунду.
  /// Приблизно: 1.0 — повільно, 1.5 — помірно, 2.5 — швидко.
  final double speed;

  /// Відстань між центрами сусідніх літер у висотах бульбашки.
  /// Має бути більшою за 1, інакше літери перекриються.
  final double spacing;

  /// Пауза перед появою першої літери.
  final Duration startDelay;

  final double bubbleSize;
  final double bubbleFontSizeFactor;
}
