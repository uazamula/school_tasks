enum FallingLettersFloor { none, fence, spikes }

class FallingLettersConfig {
  const FallingLettersConfig({
    this.speed = 1.5,
    this.spacing = 2.5,
    this.startDelay = const Duration(milliseconds: 800),
    this.bubbleSize = 56,
    this.bubbleFontSizeFactor = 1.5,
    this.floor = FallingLettersFloor.fence,
    this.floorHeight = 16,
    this.floorOverlap = 4,
  }) : assert(speed > 0),
        assert(spacing > 1),
        assert(floorHeight >= 0),
        assert(floorOverlap >= 0 && floorOverlap <= floorHeight);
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

  /// Підлога сцени: паркан, шпичаки або нічого.
  final FallingLettersFloor floor;

  /// Висота підлоги в пікселях.
  final double floorHeight;

  /// На скільки пікселів бульбашка заходить у підлогу, перш ніж лускне.
  final double floorOverlap;

  /// Наскільки лінія зіткнення вища за нижній край сцени.
  double get collisionOffset =>
      floor == FallingLettersFloor.none ? 0 : floorHeight - floorOverlap;
}
