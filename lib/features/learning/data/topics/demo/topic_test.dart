import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/grid_find_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/generation/hidden_word_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/attempts/mistake_retry_config.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/sources/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/evaluation/passing_criteria.dart';
import 'package:school_tasks/features/learning/domain/sources/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/layout/interaction_layout.dart';
import 'package:school_tasks/features/learning/domain/layout/prompt_layout.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_words_task_data.dart';
import 'package:school_tasks/features/learning/domain/sources/task_data_source.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/selection_mode.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_area_order.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_direction.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

import '../../../domain/math/rational.dart';
import '../../../domain/task_data/fraction_task_data.dart';
import '../../../domain/task_data/input_task_data.dart';
import '../../../domain/task_data/selection_task_data.dart';
import '../../../domain/task_data/slot_assembly_task_data.dart';
import '../../../domain/tasks/input_mode.dart';

final FallingWordsTaskData _wordsData = FallingWordsTaskData(
  prompt: const TaskPrompt(content: [TextContent('Набирай слова, що падають')]),
  words: const ['кіт', 'собака', 'яблуко', 'добрий день', 'сонце'],
  count: 7,
  maxRepeats: 2,
  language: Language.uk,
  // config: FallingLettersConfig(speed: 0.5, secondsPerChar: 1)
);
final TaskDataSource _posSel = CompositeTaskDataSource([
  FixedTaskDataSource([_wordsData]),
  GeneratedTaskDataSource([
    HiddenWordTaskDataGenerator(
      bank: ukWordBank,
      taskCount: 2,
      rows: 5,
      columns: 5,
      directions: {WordDirection.right},
      filter: WordFilter(wordLength: IntRange(min: 2, max: 4)),
      hintElement: HiddenWordHintElement.image,
      hintAudio: HiddenWordHintAudio.word,
      printDiagnostics: false,
    ),
    GridFindTaskDataGenerator(
      taskCount: 1,
      rows: 4,
      columns: 5,
      target: const EmojiContent('🍎'),
      distractors: GridFindTaskDataGenerator.emojis(['🍌', '🍊', '🍐']),
      minTargets: 3,
      maxTargets: 6,
    ),
    GridFindTaskDataGenerator(
      taskCount: 1,
      rows: 3,
      columns: 4,
      target: const TextContent('М'),
      distractors: GridFindTaskDataGenerator.letters(['Н', 'П', 'Л']),
      selectionMode: SelectionMode.single,
    ),
  ]),
]);

final TaskDataSource _manyTypesTasks = CompositeTaskDataSource([
  FixedTaskDataSource([
    FractionTaskData(
      prompt: TaskPrompt(content: [TextContent("З'їж 50% торта.")]),
      numerator: 1,
      denominator: 2,
      parts: 4,
    ),

    _wordsData,

    const SelectionTaskData(
      prompt: TaskPrompt(content: [TextContent('Скільки буде 2 + 2?')]),
      correctAnswers: ['4'],
      wrongAnswers: ['1', '3', '7'],
      wrongAnswerCount: 3,
    ),
    InputTaskData(
      prompt: const TaskPrompt(content: [TextContent('Скільки буде 3 + 4?')]),
      correctAnswer: Rational(7),
      inputMode: InputMode.integer,
    ),
    SlotAssemblyTaskData(
      prompt: TaskPrompt(content: [TextContent('Склади хімічну формулу')]),
      correctAnswers: ['H2', 'S', 'O4'],
      wrongAnswers: ['O3'],
      wrongAnswerCount: 1,
    ),
  ]),
]);

abstract final class Tests {
  static final Topic topic = Topic(
    id: 'shapes',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: _manyTypesTasks,
    help: 'Тестування різних типів завдань',

    evaluation: EvaluationConfig(
      weights: {
        EvaluationCriterionType.accuracy: 1,
        EvaluationCriterionType.time: 0,
      },
    ),
    passingCriteria: PassingCriteria(minimumAccuracy: 0.4),
    layout: TopicLayout(
      promptFlex: 1,
      interactionFlex: 4,
      prompt: PromptLayout(scrollable: false),
      interaction: InteractionLayout(scrollable: false),
      areaOrder: TopicAreaOrder.promptFirst,
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
    automaticTermination: AutomaticTerminationConfig(
      failureLimit: 4,
      pauseOnExitDialog: true,
    ),
    dashboard: DashboardConfig(
      showProgress: true,
      showTimer: true,
      showRemainingAttempts: true,
      showStreak: false,
    ),
    mistakeRetry: MistakeRetryConfig(maxRounds: 2),
  );
}
