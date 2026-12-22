import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/generation/selection_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/sources/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/sources/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/layout/interaction_layout.dart';
import 'package:school_tasks/features/learning/domain/layout/prompt_layout.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_count_range.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

import '../../word_content/syllable_audio_uk.dart';

final List<TaskData> selectionAllowEmptyAnswer = [
  SelectionTaskData(
    prompt: TaskPrompt(
      content: [TextContent('Познач усі фрукти. Їх може не бути.')],
    ),
    correctAnswers: [
      EmojiContent('🍎'),
      EmojiContent('🍌'),
      EmojiContent('🍐'),
      EmojiContent('🥝'),
    ],
    wrongAnswers: [
      EmojiContent('🚗'),
      EmojiContent('⚽'),
      EmojiContent('🏠'),
      EmojiContent('🦙'),
    ],
    countRange: SelectionCountRange(
      optionCount: 4,
      minCorrect: 0,
      maxCorrect: 4,
    ),
  ),
  SelectionTaskData(
    prompt: TaskPrompt(
      content: [TextContent('Познач усі приголосні. Їх може не бути.')],
    ),
    correctAnswers: [
      TextContent('М'),
      TextContent('Н'),
      TextContent('П'),
      TextContent('Р'),
    ],
    wrongAnswers: [
      TextContent('А'),
      TextContent('О'),
      TextContent('У'),
      TextContent('И'),
      TextContent('Е'),
    ],
    countRange: SelectionCountRange(
      optionCount: 4,
      minCorrect: 0,
      maxCorrect: 4,
    ),
  ),
];

abstract final class TopicSelectionAllowEmptyAnswer {
  static final Topic topic = Topic(
    id: 'selection_allow_empty_answer',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      FixedTaskDataSource([...selectionAllowEmptyAnswer]),
    ]),
    help: 'Тестування selection',
    evaluation: EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    layout: TopicLayout(
      promptFlex: 1,
      interactionFlex: 2,
      prompt: PromptLayout(scrollable: false),
      interaction: InteractionLayout(scrollable: false),
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
  );
}

final GeneratedTaskDataSource selectionGenerators = GeneratedTaskDataSource([
  // A: слово + аудіо → зображення
  SelectionTaskDataGenerator(
    bank: ukWordBank,
    taskCount: 2,
    promptElement: SelectionElement.word,
    promptAudio: SelectionAudio.word,
    optionElement: SelectionElement.image,
    printDiagnostics: false,
  ),

  // B: зображення → слова
  SelectionTaskDataGenerator(
    bank: ukWordBank,
    taskCount: 2,
    promptElement: SelectionElement.image,
    optionElement: SelectionElement.word,
    optionAudio: SelectionAudio.word,
    filter: WordFilter(wordLength: IntRange(min: 3, max: 7)),
    printDiagnostics: false,
  ),

  // C: аудіо → слово
  SelectionTaskDataGenerator(
    bank: ukWordBank,
    taskCount: 2,
    promptElement: SelectionElement.none,
    promptAudio: SelectionAudio.word,
    optionElement: SelectionElement.word,
    printDiagnostics: false,
  ),
]);

abstract final class TopicSelectionGenerators {
  static final Topic topic = Topic(
    id: 'selection_generators',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([selectionGenerators]),
    help: 'Тестування selection generators',
    evaluation: EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    layout: TopicLayout(
      promptFlex: 1,
      interactionFlex: 2,
      prompt: PromptLayout(scrollable: false),
      interaction: InteractionLayout(scrollable: false),
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
  );
}

final GeneratedTaskDataSource selectionGeneratorsPartsOfWord =
    GeneratedTaskDataSource([
      // Зображення → склади слова (усі склади)
      SelectionTaskDataGenerator(
        bank: ukWordBank,
        // targetFontSize: 56,
        // targetHeight: 260,
        taskCount: 2,
        promptElement: SelectionElement.image,
        promptAudio: SelectionAudio.word,
        optionElement: SelectionElement.syllable,
        optionAudio: SelectionAudio.syllable,
        syllableAudio: syllableAudioUk,
        answerMode: SelectionAnswerMode.all,
        optionCount: 6,
        textCase: MatchingTextCase.uppercase,
        position: SyllableSearchPosition.first,
        distractorMode: SelectionDistractorMode.similar,
        filter: WordFilter(
          syllableCount: IntRange(min: 2, max: 3),
          syllablePattern: 'р?',
          longestSyllableLength: IntRange(min: 2, max: 3),
        ),
        skipRepeatedParts: true,
        printDiagnostics: false,
      ),

      // Слово → перша літера
      SelectionTaskDataGenerator(
        bank: ukWordBank,
        taskCount: 2,
        promptElement: SelectionElement.image,
        optionElement: SelectionElement.letter,
        position: SyllableSearchPosition.first,
        textCase: MatchingTextCase.uppercase,
        distractorMode: SelectionDistractorMode.similar,
        optionCount: 4,
        printDiagnostics: false,
      ),

      // Склад → зображення слів з цим складом (0..усі)
      SelectionTaskDataGenerator(
        bank: ukWordBank,
        taskCount: 2,
        promptElement: SelectionElement.syllable,
        promptAudio: SelectionAudio.syllable,
        syllableAudio: syllableAudioUk,
        optionElement: SelectionElement.image,
        countRange: SelectionCountRange(
          optionCount: 4,
          minCorrect: 0,
          maxCorrect: 4,
        ),
        printDiagnostics: false,
      ),
    ]);

abstract final class TopicSelectionGeneratorsParts {
  static final Topic topic = Topic(
    id: 'selection_generators_parts',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([selectionGeneratorsPartsOfWord]),
    help: 'Тестування selection generators з частинками слова',
    evaluation: EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    layout: TopicLayout(
      promptFlex: 2,
      interactionFlex: 3,
      prompt: PromptLayout(scrollable: false),
      interaction: InteractionLayout(scrollable: false),
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
  );
}
