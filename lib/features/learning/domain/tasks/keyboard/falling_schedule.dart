import 'dart:math';

/// Розклад появ і час падіння для елементів різної довжини.
class FallingSchedule {
  const FallingSchedule({required this.fallDuration, required this.spawnTimes});

  final Duration fallDuration;
  final List<Duration> spawnTimes;

  /// Режим слів: час падіння й інтервали залежать від довжини елементів.
  ///
  /// Швидкість спільна для всіх елементів, тому найнижчий завжди найстаріший.
  /// - час падіння не менший за `найдовший * secondsPerChar + reserveSeconds`;
  /// - інтервал після елемента не менший за `довжина * secondsPerChar`;
  /// - відстань між сусідніми елементами не менша за [spacingPx].
  factory FallingSchedule.byLength({
    required List<int> lengths,
    required double travelPx,
    required double speedPxPerSecond,
    required double spacingPx,
    required double secondsPerChar,
    required double reserveSeconds,
    Duration startDelay = Duration.zero,
  }) {
    if (lengths.isEmpty) {
      throw ArgumentError('lengths must not be empty.');
    }

    final longest = lengths.reduce((a, b) => max(a, b));

    final fallSeconds = max(
      travelPx / speedPxPerSecond,
      longest * secondsPerChar + reserveSeconds,
    );

    // Відстань між елементами = швидкість * інтервал, звідси мінімум інтервалу.
    final minGapSeconds = spacingPx * fallSeconds / travelPx;

    final times = <Duration>[];
    var current = startDelay;

    for (final length in lengths) {
      times.add(current);

      final gap = max(minGapSeconds, length * secondsPerChar);
      current += Duration(microseconds: (gap * 1e6).round());
    }

    return FallingSchedule(
      fallDuration: Duration(microseconds: (fallSeconds * 1e6).round()),
      spawnTimes: times,
    );
  }
}
