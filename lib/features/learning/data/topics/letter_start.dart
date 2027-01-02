import '../../domain/tasks/content/task_content.dart';
import '../../domain/topic/learning_node.dart';
import '../../domain/topic/learning_node_type.dart';

/// Літера для теми «слова, що починаються на літеру».
class LetterStart {
  const LetterStart(
    this.code,
    this.letter,
    this.picture, {
    this.tasks = 7,
    this.maxCorrect = 2,
  });

  /// Латинський код для id. Не змінювати: за id зберігаються результати.
  final String code;
  final String letter;

  /// Малюнок на плитці теми.
  final TaskContent picture;

  /// Скільки завдань генерувати.
  final int tasks;

  /// Найбільша кількість правильних варіантів у завданні.
  final int maxCorrect;

  String get id => '${code}_start_selection';

  LearningNode get node => LearningNode(
    id: id,
    titleKey: 'Letter $letter 🇺🇦',
    type: LearningNodeType.topic,
    titleContent: [TextContent(letter), picture],
  );

  static const List<LetterStart> vowels = [
    LetterStart('a', 'А', EmojiContent('🍍')),
    LetterStart(
      'e',
      'Е',
      ImageContent('assets/images/excavator.png'),
      tasks: 4,
      maxCorrect: 1,
    ),
    LetterStart('i', 'І', EmojiContent('🦃')),
    LetterStart('o', 'О', EmojiContent('🥒')),
    LetterStart('u', 'У', EmojiContent('🌪'), tasks: 4, maxCorrect: 1),
  ];

  static const List<LetterStart> others = [
    LetterStart('b', 'Б', EmojiContent('🥁')),
    LetterStart('v', 'В', EmojiContent('🏺')),
    LetterStart('h', 'Г', EmojiContent('🍐')),
    LetterStart(
      'g',
      'Ґ',
      ImageContent('assets/images/crow.png'),
      tasks: 3,
      maxCorrect: 1,
    ),
    LetterStart('d', 'Д', EmojiContent('🚪')),
    LetterStart('je', 'Є', EmojiContent('🦝'), tasks: 2, maxCorrect: 1),
    LetterStart('zh', 'Ж', EmojiContent('🐸')),
    LetterStart('z', 'З', EmojiContent('⭐')),
    LetterStart('ji', 'Ї', EmojiContent('🦔'), tasks: 2, maxCorrect: 1),
    LetterStart('j', 'Й', EmojiContent('🪀'), tasks: 2, maxCorrect: 1),
    LetterStart('k', 'К', EmojiContent('🐈')),
    LetterStart('l', 'Л', EmojiContent('🦁')),
    LetterStart('m', 'М', EmojiContent('🥕')),
    LetterStart('n', 'Н', EmojiContent('✂️')),
    LetterStart('p', 'П', EmojiContent('🐧')),
    LetterStart('r', 'Р', EmojiContent('🐟')),
    LetterStart('s', 'С', EmojiContent('🐘')),
    LetterStart('t', 'Т', EmojiContent('🐅')),
    LetterStart('f', 'Ф', EmojiContent('🦩')),
    LetterStart('kh', 'Х', EmojiContent('🐹')),
    LetterStart('ts', 'Ц', EmojiContent('🧅'), tasks: 2, maxCorrect: 1),
    LetterStart('ch', 'Ч', EmojiContent('🐢')),
    LetterStart('sh', 'Ш', EmojiContent('🍫')),
    LetterStart('shch', 'Щ', EmojiContent('🐶'), tasks: 2, maxCorrect: 1),
    LetterStart('ju', 'Ю', EmojiContent('🛖'), tasks: 2, maxCorrect: 1),
    LetterStart('ja', 'Я', EmojiContent('🍎')),
  ];

  static const List<LetterStart> all = [...vowels, ...others];
}
