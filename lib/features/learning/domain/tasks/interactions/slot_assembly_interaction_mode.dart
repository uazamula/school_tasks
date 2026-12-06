sealed class SlotAssemblyInteractionMode {
  const SlotAssemblyInteractionMode();
}

/// Що відбувається, коли падаючий блок досягає низу.
enum FallingEdgeBehavior {
  /// Помилка (як неправильна спроба), коротка пауза й нове падіння згори.
  failAndRestart,

  /// Тема завершується.
  endTopic,
}

class PressForSlotInteractionMode extends SlotAssemblyInteractionMode {
  const PressForSlotInteractionMode({
    this.fallingElementsEnabled = false,
    this.flightAnimationEnabled = false,
    this.fallingDuration = const Duration(seconds: 10),
    this.flightDuration = const Duration(milliseconds: 700),
    this.edgeBehavior = FallingEdgeBehavior.failAndRestart,
    this.edgeRestartDelay = const Duration(milliseconds: 600),
  });

  final bool fallingElementsEnabled;
  final bool flightAnimationEnabled;

  /// Тривалість падіння повного блока від верху до низу.
  final Duration fallingDuration;

  /// Тривалість переміщення вибраного елемента до слота.
  final Duration flightDuration;

  /// Реакція на досягнення низу.
  final FallingEdgeBehavior edgeBehavior;

  /// Скільки блок стоїть унизу перед новим падінням
  /// ([FallingEdgeBehavior.failAndRestart]).
  final Duration edgeRestartDelay;
}

class DragToSlotInteractionMode extends SlotAssemblyInteractionMode {
  const DragToSlotInteractionMode({this.dragScale = 1.0});

  /// Масштаб бульбашки під час перетягування.
  final double dragScale;
}
