import '../../domain/tasks/content/task_content.dart';
import '../../domain/topic/learning_node.dart';
import '../../domain/topic/learning_node_type.dart';
import '../../domain/word_content/syllable_search_position.dart';
import '../content_shortcuts.dart';

/// Літера для теми «слова з літерою на заданій позиції».
class LetterTopic {
  const LetterTopic(
    this.code,
    this.letter,
    this.picture, {
    this.tasks = 7,
    this.maxCorrect = 2,
    this.audio = true,
  }) : position = SyllableSearchPosition.first;

  const LetterTopic.end(
    this.code,
    this.letter,
    this.picture, {
    this.tasks = 7,
    this.maxCorrect = 2,
    this.audio = true,
  }) : position = SyllableSearchPosition.last;

  const LetterTopic.middle(
    this.code,
    this.letter,
    this.picture, {
    this.tasks = 7,
    this.maxCorrect = 2,
    this.audio = true,
  }) : position = SyllableSearchPosition.middle;

  /// Латинський код для id. Не змінювати: за id зберігаються результати.
  final String code;
  final String letter;

  /// Малюнок на плитці теми.
  final TaskContent picture;

  /// Скільки завдань генерувати.
  final int tasks;

  /// Найбільша кількість правильних варіантів у завданні.
  final int maxCorrect;

  /// Чи озвучувати літеру в умові.
  final bool audio;

  final SyllableSearchPosition position;

  String get id => switch (position) {
    SyllableSearchPosition.last => '${code}_end_selection',
    SyllableSearchPosition.middle => '${code}_middle_selection',
    _ => '${code}_start_selection',
  };

  LearningNode get node {
    final (title, label) = switch (position) {
      SyllableSearchPosition.last => ('end ', '-$letter'),
      SyllableSearchPosition.middle => ('middle ', '-$letter-'),
      _ => ('', letter),
    };

    return LearningNode(
      id: id,
      titleKey: 'Letter $title$letter 🇺🇦',
      type: LearningNodeType.topic,
      titleContent: [TextContent(label), picture],
    );
  }

  static final List<LetterTopic> startVowels = [
    LetterTopic('a', 'А', EmojiContent('🍍')),
    LetterTopic('e', 'Е', img('excavator'), tasks: 4, maxCorrect: 1),
    LetterTopic('i', 'І', EmojiContent('🦃')),
    LetterTopic('o', 'О', EmojiContent('🥒')),
    LetterTopic('u', 'У', EmojiContent('🌪'), tasks: 4, maxCorrect: 1),
  ];

  static final List<LetterTopic> startOthers = [
    LetterTopic('b', 'Б', EmojiContent('🥁')),
    LetterTopic('v', 'В', EmojiContent('🏺')),
    LetterTopic('h', 'Г', EmojiContent('🍐')),
    LetterTopic('g', 'Ґ', img('crow'), tasks: 3, maxCorrect: 1),
    LetterTopic('d', 'Д', EmojiContent('🚪')),
    LetterTopic('je', 'Є', EmojiContent('🦝'), tasks: 2, maxCorrect: 1),
    LetterTopic('zh', 'Ж', EmojiContent('🐸')),
    LetterTopic('z', 'З', EmojiContent('⭐')),
    LetterTopic('ji', 'Ї', EmojiContent('🦔'), tasks: 2, maxCorrect: 1),
    LetterTopic('j', 'Й', img('yoga'), tasks: 2, maxCorrect: 1),
    LetterTopic('k', 'К', EmojiContent('🐈')),
    LetterTopic('l', 'Л', EmojiContent('🦁')),
    LetterTopic('m', 'М', EmojiContent('🥕')),
    LetterTopic('n', 'Н', EmojiContent('✂️')),
    LetterTopic('p', 'П', EmojiContent('🐓')),
    LetterTopic('r', 'Р', EmojiContent('🐟')),
    LetterTopic('s', 'С', EmojiContent('🐘')),
    LetterTopic('t', 'Т', EmojiContent('🐅')),
    LetterTopic('f', 'Ф', EmojiContent('🦩')),
    LetterTopic('kh', 'Х', EmojiContent('🐹')),
    LetterTopic('ts', 'Ц', EmojiContent('🧅'), tasks: 2, maxCorrect: 1),
    LetterTopic('ch', 'Ч', EmojiContent('🐢')),
    LetterTopic('sh', 'Ш', EmojiContent('🍫')),
    LetterTopic('shch', 'Щ', EmojiContent('🐶'), tasks: 2, maxCorrect: 1),
    LetterTopic('ju', 'Ю', EmojiContent('🍲'), tasks: 2, maxCorrect: 1),
    LetterTopic('ja', 'Я', EmojiContent('🍎')),
  ];

  static final List<LetterTopic> atEnd = [
    LetterTopic.end('a', 'А', EmojiContent('🐄')),
    LetterTopic.end('e', 'Е', EmojiContent('☀️'), tasks: 4, maxCorrect: 1),
    LetterTopic.end('y', 'И', EmojiContent('👖')),
    LetterTopic.end('i', 'І', EmojiContent('🎿'), tasks: 4, maxCorrect: 1),
    LetterTopic.end('o', 'О', EmojiContent('🍏')),
    LetterTopic.end('u', 'У', EmojiContent('🦘'), tasks: 2, maxCorrect: 1),
    LetterTopic.end(
      'soft',
      'Ь',
      EmojiContent('🐎'),
      tasks: 2,
      maxCorrect: 1,
      audio: false,
    ),
  ];

  static final List<LetterTopic> inMiddle = [
    LetterTopic.middle('a', 'А', EmojiContent('🍌')),
    LetterTopic.middle('e', 'Е', EmojiContent('🌳')),
    LetterTopic.middle('y', 'И', EmojiContent('🐳')),
    LetterTopic.middle('i', 'І', EmojiContent('🐈')),
    LetterTopic.middle('o', 'О', EmojiContent('🐘')),
    LetterTopic.middle('u', 'У', EmojiContent('🍐')),
    LetterTopic.middle(
      'soft',
      'Ь',
      EmojiContent('🐬'),
      tasks: 2,
      maxCorrect: 1,
      audio: false,
    ),
    LetterTopic.middle('j', 'Й', EmojiContent('🫖'), tasks: 2, maxCorrect: 1),
  ];

  static final List<LetterTopic> all = [
    ...startVowels,
    ...startOthers,
    ...atEnd,
    ...inMiddle,
  ];
}
