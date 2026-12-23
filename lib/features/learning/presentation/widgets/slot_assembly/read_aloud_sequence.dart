import 'dart:async';

/// Порядок озвучення без Flutter: склади по черзі, потім усе слово.
class ReadAloudSequence {
  ReadAloudSequence({
    required this.slotCount,
    required this.playSlot,
    required this.playWord,
    required this.onHighlight,
    this.startPause = const Duration(milliseconds: 300),
    this.minStep = const Duration(milliseconds: 700),
    this.pause = const Duration(milliseconds: 400),
    this.wordPause = const Duration(milliseconds: 600),
  });

  final int slotCount;
  final Future<void> Function(int slot) playSlot;
  final Future<void> Function() playWord;
  final void Function(Set<int> slots) onHighlight;

  /// Пауза між складанням слова і початком читання.
  final Duration startPause;

  /// Найменша тривалість підсвічування (коли звуку немає або він короткий).
  final Duration minStep;
  final Duration pause;
  final Duration wordPause;

  final Completer<void> _skipped = Completer<void>();

  bool get isSkipped => _skipped.isCompleted;

  void skip() {
    if (!isSkipped) _skipped.complete();
  }

  Future<void> run() async {
    await _orSkip(Future<void>.delayed(startPause));

    // Односкладове слово не повторюємо: одразу читаємо все.
    if (slotCount > 1) {
      for (var i = 0; i < slotCount && !isSkipped; i++) {
        onHighlight({i});
        await _orSkip(
          Future.wait([playSlot(i), Future<void>.delayed(minStep)]),
        );
        if (isSkipped) break;

        onHighlight(const {});
        await _orSkip(
          Future<void>.delayed(i == slotCount - 1 ? wordPause : pause),
        );
      }
    }

    if (!isSkipped) {
      onHighlight({for (var i = 0; i < slotCount; i++) i});
      await _orSkip(
        Future.wait([playWord(), Future<void>.delayed(minStep * 2)]),
      );
    }

    onHighlight(const {});
  }

  Future<void> _orSkip(Future<void> action) =>
      Future.any([action, _skipped.future]);
}
