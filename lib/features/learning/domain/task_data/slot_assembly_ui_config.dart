/// Як визначається ширина бульбашок, коли вони можуть розтягуватися.
enum SlotAssemblyBubbleWidthMode {
  /// Кожна бульбашка має ширину за своїм текстом.
  individual,

  /// Усі бульбашки такі ж широкі, як найширша.
  uniform,
}

/// Як визначається ширина слотів.
enum SlotWidthMode {
  /// Усі слоти однакові: за середньою довжиною правильних відповідей
  /// (не менше двох символів). Ширина не змінюється під час гри.
  average,

  /// Кожен слот за своєю правильною відповіддю. Це підказка про довжину.
  perCorrectAnswer,

  /// Початкова ширина як в average,
  /// заповнений слот підлаштовується під ширину свого тексту
  growing,
}

class SlotAssemblyUiConfig {
  const SlotAssemblyUiConfig({
    this.bubbleFontSizeFactor = 1.5,
    this.slotWidthPerCharacter = 26.0,
    this.slotWidthMode = SlotWidthMode.perCorrectAnswer,
    this.emptySlotText = '',
    this.bubbleHeight = 60.0,
    this.slotHeight = 56.0,
    this.bubbleExpandsHorizontally = false,
    this.bubbleMaxWidth = 270.0,
    this.bubbleWidthMode = SlotAssemblyBubbleWidthMode.individual,
    this.showSlotHints = false,
    this.slotHorizontalPadding = 2.0,
    this.slotMinWidth = 28.0,
    this.slotSpacing = 4.0,
    this.slotFontSize = 38.0,
    this.slotMatchesBubble = false,
  });

  /// Чи брати розмір шрифту й розміри слотів від бульбашки: гарнітура,
  /// насиченість і розмір тексту однакові, системний масштаб не діє.
  /// Тоді [slotFontSize], [slotHeight], [slotMinWidth] і
  /// [slotWidthPerCharacter] ігноруються.
  /// Автор теми сам задає [bubbleHeight] (щоб текст вміщувався по висоті),
  /// [bubbleFontSizeFactor] і [bubbleExpandsHorizontally].
  final bool slotMatchesBubble;

  /// Множник розміру шрифту titleMedium для тексту в бульбашці.
  final double bubbleFontSizeFactor;

  /// запасна ширина символа для вмісту, який не є текстом
  final double slotWidthPerCharacter;

  /// Як визначається ширина слотів. Слот ніколи не ширший за доступну
  /// ширину: довший вміст стискається в один рядок.
  final SlotWidthMode slotWidthMode;

  /// Що показано в порожньому слоті (наприклад, «?» або «*»), блідим
  /// кольором. Підказка ([showSlotHints]) має пріоритет.
  final String emptySlotText;

  /// Висота круглої бульбашки.
  final double bubbleHeight;

  /// Мінімальна висота слота.
  final double slotHeight;

  /// Чи можуть бульбашки розтягуватися в горизонтальний «стадіон»
  /// для довгих текстів. Висота лишається [bubbleHeight], текст
  /// завжди в один рядок; короткі тексти лишаються колами.
  final bool bubbleExpandsHorizontally;

  /// Найбільша ширина бульбашки. Довший текст стискається.
  final double bubbleMaxWidth;

  /// Індивідуальна чи однакова ширина розтягнутих бульбашок.
  final SlotAssemblyBubbleWidthMode bubbleWidthMode;

  /// Чи показувати в порожніх слотах правильний елемент блідим кольором.
  /// Після доставки елемент стає яскравим. Корисно для вивчення нових
  /// символів: ієрогліфів, хангилю, графічних знаків.
  final bool showSlotHints;

  /// Горизонтальний відступ між текстом і краєм слота (з кожного боку).
  final double slotHorizontalPadding;

  /// Найменша ширина слота. Для вузьких літер (і, ї, l) можна зменшити,
  /// щоб склади у слоті стояли щільніше.
  final double slotMinWidth;

  /// Відстань між слотами по горизонталі й між рядами слотів.
  final double slotSpacing;

  /// Розмір шрифта тексту в слотах (до масштабування системою).
  final double slotFontSize;
}
