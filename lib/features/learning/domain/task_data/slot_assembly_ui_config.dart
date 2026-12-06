/// Як визначається ширина бульбашок, коли вони можуть розтягуватися.
enum SlotAssemblyBubbleWidthMode {
  /// Кожна бульбашка має ширину за своїм текстом.
  individual,

  /// Усі бульбашки такі ж широкі, як найширша.
  uniform,
}

class SlotAssemblyUiConfig {
  const SlotAssemblyUiConfig({
    this.bubbleFontSizeFactor = 1.5,
    this.slotWidthPerCharacter = 26.0,
    this.bubbleHeight = 60.0,
    this.slotHeight = 56.0,
    this.bubbleExpandsHorizontally = false,
    this.bubbleMaxWidth = 270.0,
    this.bubbleWidthMode = SlotAssemblyBubbleWidthMode.individual,
    this.showSlotHints = false,
  });

  /// Множник розміру шрифту titleMedium для тексту в бульбашці.
  final double bubbleFontSizeFactor;

  /// Ширина слота на один ефективний символ.
  /// Підрядкові цифри враховуються як 0.5 символу.
  final double slotWidthPerCharacter;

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
}
