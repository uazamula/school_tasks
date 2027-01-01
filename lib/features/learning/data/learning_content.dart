import 'package:school_tasks/features/learning/data/topics/demo/topic_addition_digits.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_addition_within_10.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_coding.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_english_words.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_fractions.dart';
import 'package:school_tasks/features/learning/data/topics/topic_image_letter_selection.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_keyboard_trainer.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_languages_demo.dart';
import 'package:school_tasks/features/learning/data/topics/topic_letter_image_selection.dart';
import 'package:school_tasks/features/learning/data/topics/topic_letter_position_selection.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_matching_demo.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_memory_demo.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_mult_sel.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_multiplication_table.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_percents.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_position_selection.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_selection.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_slot_assembly_demo.dart';
import 'package:school_tasks/features/learning/data/topics/topic_matching_image_letter.dart';
import 'package:school_tasks/features/learning/data/topics/topic_memory_letter_image.dart';
import 'package:school_tasks/features/learning/data/topics/topic_memory_syllable_image.dart';
import 'package:school_tasks/features/learning/data/topics/topic_memory_word_image.dart';
import 'package:school_tasks/features/learning/data/topics/topic_slot_syllables.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_test.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_test_audio.dart';
import 'package:school_tasks/features/learning/data/topics/demo/topic_word_input.dart';
import 'package:school_tasks/features/learning/data/topics/topic_word_input_generator.dart';
import 'package:school_tasks/features/learning/domain/topic/learning_node.dart';
import 'package:school_tasks/features/learning/domain/topic/learning_node_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';

import '../domain/topic/learning_node_style.dart';

abstract final class LearningContent {
  static const List<LearningNode> items = [
    LearningNode(
      id: 'letters',
      titleKey: 'Letters',
      type: LearningNodeType.knowledgeLevel,
      children: [
        LearningNode(
          id: 'letters_at_start',
          titleKey: 'Голосні на початку',
          type: LearningNodeType.section,
          style: LearningNodeStyle(
            tileTone: TileTone.blue,
            resultTone: TileTone.green,
          ),
          children: [
            LearningNode(
              id: 'a_start_selection',
              titleKey: 'Letter A 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [TextContent('А'), EmojiContent('🍍')],
            ),
            LearningNode(
              id: 'e_start_selection',
              titleKey: 'Letter Е 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [
                TextContent('Е'),
                ImageContent('assets/images/excavator.png'),
              ],
            ),
            LearningNode(
              id: 'i_start_selection',
              titleKey: 'Letter І 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [TextContent('І'), EmojiContent('🦃')],
            ),
            LearningNode(
              id: 'o_start_selection',
              titleKey: 'Letter О 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [TextContent('О'), EmojiContent('🥒')],
            ),
            LearningNode(
              id: 'u_start_selection',
              titleKey: 'Letter У 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [TextContent('У'), EmojiContent('🌪')],
            ),
          ],
        ),
        LearningNode(
          id: 'letters_inside',
          titleKey: 'Голосні всередині',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'aieou_middle_selection',
              titleKey: 'Letter _AOEIU_ 🇺🇦',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'aieou_last_selection',
              titleKey: 'Letter _AOEIU 🇺🇦',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'aieouy_pos_selection',
              titleKey: 'PosSel letters 🇺🇦',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'img_prompt_letters_start_sel',
              titleKey: 'image prompt sel letters 🇺🇦',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'matching_letter_start',
              titleKey: 'Matching letter start 🇺🇦',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'memory_endless_letter_start_image',
              titleKey: 'Memory letter start 🇺🇦',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'slot_syllable_3l_word',
              titleKey: 'Simplest words 🇺🇦',
              type: LearningNodeType.topic,
            ),
          ],
        ),
      ],
    ),
    LearningNode(
      id: 'syllables',
      titleKey: 'Syllables',
      type: LearningNodeType.knowledgeLevel,
      children: [
        LearningNode(
          id: 'syllables_at_start',
          titleKey: 'Syllables At Start',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'slot_syllable_b',
              titleKey: 'Put word together 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [
                TextContent('Б'),
                EmojiContent('🍌'),
                EmojiContent('🦫'),
              ],
            ),
            LearningNode(
              id: 'memory_endless_syllables_easy',
              titleKey: 'Memory syllables 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [TextContent('БА'), EmojiContent('🍌')],
            ),
          ],
        ),
      ],
    ),
    LearningNode(
      id: 'words',
      titleKey: 'Words',
      type: LearningNodeType.knowledgeLevel,
      children: [
        LearningNode(
          id: 'words_memory',
          titleKey: 'Words Memory',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'memory_endless_word_image4',
              titleKey: 'Memory pairs 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [TextContent('БИК'), EmojiContent('🐂')],
            ),
            LearningNode(
              id: 'word_input_easy',
              titleKey: 'Word Input 🇺🇦',
              type: LearningNodeType.topic,
              titleContent: [TextContent('Б-И-К')],
            ),
          ],
        ),
      ],
    ),
    LearningNode(
      id: 'grade_1',
      titleKey: 'grade1',
      type: LearningNodeType.knowledgeLevel,
      children: [
        LearningNode(
          id: 'keyboard_game',
          titleKey: 'Keyboard Games',
          type: LearningNodeType.section,
          style: LearningNodeStyle(
            tileTone: TileTone.blue,
            resultTone: TileTone.orange,
          ),
          children: [
            LearningNode(
              id: 'keyboard_letters_uk',
              titleKey: 'Keyboard Games 🇺🇦',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'keyboard_letters_tr',
              titleKey: 'Keyboard Games 🇹🇷',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'keyboard_letters_en',
              titleKey: 'Keyboard Games 🇬🇧',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'keyboard_words_uk',
              titleKey: 'Type words',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'addition',
          titleKey: 'addition',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'addition_digits',
              titleKey:
                  'additionDigits additionDigits additionDigits additionDigits',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'addition_within_10',
              titleKey: 'additionWithin10',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'geometry',
          titleKey: 'Tests',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'shapes',
              titleKey: 'tests',
              type: LearningNodeType.topic,
              titleContent: [
                TextContent('А'),
                ImageContent('assets/images/harp.png'),
                EmojiContent('🍍'),
              ],
            ),
            LearningNode(
              id: 'memory_endless_en',
              titleKey: 'English words',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'keyboard_letters',
              titleKey: 'Test Keyboard Game',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'slot_assembly_demo',
              titleKey: 'Slot Assembly Demo',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'test_audio_content',
              titleKey: 'Test Audio Content',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'word_input',
          titleKey: 'Word Input Tasks',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'word_input_fixed',
              titleKey: 'Word Input Fixed',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'selection_tasks',
          titleKey: 'Selection',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'selection_allow_empty_answer',
              titleKey: 'allow empty answer',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'selection_generators',
              titleKey: 'selection generators',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'selection_generators_parts',
              titleKey: 'selection generators with M, MA',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'position_selection',
          titleKey: 'Position Selection',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'position_selection_generators',
              titleKey: 'Find items',
              type: LearningNodeType.topic,
              titleContent: [TextContent('БРКІТН')],
            ),
          ],
        ),
        LearningNode(
          id: 'coding_section',
          titleKey: 'Кодування даних',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'coding1',
              titleKey: 'Кодування даних',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'multiplication',
          titleKey: 'Множення',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'multiplication_table',
              titleKey: 'Таблиця множення input',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'multiplication_table_selected',
              titleKey: 'Таблиця множення selection',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'parts',
          titleKey: 'Частини',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'fractions',
              titleKey: 'Дроби',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'percents',
              titleKey: 'Відсотки',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'matching_section',
          titleKey: 'Matching',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'matching_syllables',
              titleKey: 'Matching generator',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'memory_section',
          titleKey: 'Memory',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'memory_finite',
              titleKey: 'Memory: дошка',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'memory_endless',
              titleKey: 'Memory: серія',
              type: LearningNodeType.topic,
            ),
            LearningNode(
              id: 'memory_goal',
              titleKey: 'Memory: goal',
              type: LearningNodeType.topic,
            ),
          ],
        ),
        LearningNode(
          id: 'languages_section',
          titleKey: 'Languages Demo',
          type: LearningNodeType.section,
          children: [
            LearningNode(
              id: 'languages_memory',
              titleKey: 'Memory: 2 languages',
              type: LearningNodeType.topic,
            ),
          ],
        ),
      ],
    ),
  ];

  static final Map<String, Topic> topics = {
    'addition_digits': AdditionDigits.topic,
    'addition_within_10': AdditionWithin10.topic,
    'shapes': Tests.topic,
    'multiplication_table': MultiplicationTable.topic,
    'multiplication_table_selected': MultiplicationTableSelected.topic,
    'fractions': Fractions.topic,
    'percents': Percents.topic,
    'coding1': TopicCoding.topicCoding,
    'memory_finite': MemoryFiniteDemo.topic,
    'memory_endless': MemoryEndlessDemo.topic,
    'memory_goal': MemoryGoalDemo.topic,
    'matching_syllables': MatchingSyllablesGeneratorDemo.topic,
    'languages_memory': MemoryLanguagesDemo.topic,
    'test_audio_content': TopicAudioContentTest.topic,
    'position_selection_generators': TopicPositionSelection.topic,
    'selection_allow_empty_answer': TopicSelectionAllowEmptyAnswer.topic,
    'selection_generators': TopicSelectionGenerators.topic,
    'selection_generators_parts': TopicSelectionGeneratorsParts.topic,
    'word_input_fixed': TopicWordInputFixed.topic,
    'keyboard_letters': TopicKeyboardTrainer.topic,
    'keyboard_letters_uk': TopicKeyboardLanguages.topicUk,
    'keyboard_letters_tr': TopicKeyboardLanguages.topicTr,
    'keyboard_letters_en': TopicKeyboardLanguages.topicEn,
    'memory_endless_en': MemoryEndlessEn.topic,
    'keyboard_words_uk': TopicTypeWords.topic,
    'slot_assembly_demo': SlotAssemblyDemo.topic,
    'a_start_selection': TopicLettersImageSelection.topicAStart,
    'e_start_selection': TopicLettersImageSelection.topicEStart,
    'i_start_selection': TopicLettersImageSelection.topicIStart,
    'o_start_selection': TopicLettersImageSelection.topicOStart,
    'u_start_selection': TopicLettersImageSelection.topicUStart,

    'aieou_middle_selection': TopicLettersImageSelection.topicAEIOUMiddle,
    'aieou_last_selection': TopicLettersImageSelection.topicAEIOULast,
    'aieouy_pos_selection': TopicLettersPositionSelection.topicAEIOUYPosSel,
    'img_prompt_letters_start_sel': TopicImageLetterSelection.topicLettersStart,
    'slot_syllable_b': TopicSlotSyllables.topicLetterB,
    'memory_endless_syllables_easy': MemoryEndlessSyllables.topicEasy,
    'memory_endless_word_image4': MemoryEndlessWords.topic4,
    'matching_letter_start': MatchingParts.topicLetterStart,
    'memory_endless_letter_start_image': MemoryEndlessParts.topicLetterStart,
    'word_input_easy': TopicWordInputGenerator.topicEasy,
    'slot_syllable_3l_word': TopicSlotSyllables.topic3LetterWord,
  };

  static Topic getTopic(String topicId) {
    return topics[topicId]!;
  }
}
