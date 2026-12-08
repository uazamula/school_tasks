import 'package:school_tasks/features/learning/domain/task_data/falling_letters_config.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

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
    this.keyboard,
    this.floor = FallingLettersFloor.none,
    this.floorHeight = 20,
    this.floorOverlap = 5,
  }) : assert(floorHeight >= 0),
       assert(floorOverlap >= 0 && floorOverlap <= floorHeight);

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

  /// Клавіатурне керування; null — вимкнено. Потрібне послідовне
  /// заповнення слотів зліва направо.
  final SlotAssemblyKeyboardConfig? keyboard;

  /// Підлога внизу області падіння: паркан, шпичаки або нічого.
  final FallingLettersFloor floor;

  /// Висота підлоги в пікселях.
  final double floorHeight;

  /// На скільки пікселів видимий низ блока заходить у підлогу.
  final double floorOverlap;
}

class DragToSlotInteractionMode extends SlotAssemblyInteractionMode {
  const DragToSlotInteractionMode({this.dragScale = 1.0});

  /// Масштаб бульбашки під час перетягування.
  final double dragScale;
}

/// Керування падаючими/натискуваними варіантами з фізичної клавіатури.
class SlotAssemblyKeyboardConfig {
  const SlotAssemblyKeyboardConfig({
    required this.language,
    this.caseSensitive = false,
  });

  /// Мова розкладки: за нею визначається, які символи мають значення.
  final Language language;

  /// Чи важливий регістр (РИ ≠ ри).
  final bool caseSensitive;
}
