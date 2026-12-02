import 'package:school_tasks/features/learning/data/fixed_task_data/fixed_data_position_selection.dart';
import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/grid_find_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/generation/hidden_word_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank.dart';
import 'package:school_tasks/features/learning/domain/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/evaluation/passing_criteria.dart';
import 'package:school_tasks/features/learning/domain/evaluation/time_evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/interaction_layout.dart';
import 'package:school_tasks/features/learning/domain/prompt_layout.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_letters_task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/selection_mode.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/keyboard_rows.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic.dart';
import 'package:school_tasks/features/learning/domain/topic_area_order.dart';
import 'package:school_tasks/features/learning/domain/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_direction.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

final FallingLettersTaskData _typingData = FallingLettersTaskData.uniform(
  prompt: const TaskPrompt(
    content: [TextContent('Натискай літери, що падають')],
  ),
  // Верхній ряд англійської розкладки, кожна літера по 2 рази.
  letters: KeyboardRows.row(Language.en, KeyboardRow.top),
  repeat: 2,
  language: Language.en,
);

abstract final class Tests {
  static final Topic topic = Topic(
    id: 'shapes',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      FixedTaskDataSource([_typingData]),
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

      FixedTaskDataSource([...positionSelectionTasks]),
    ]),
    help: 'Тестування різних типів завдань',

    evaluation: EvaluationConfig(
      weights: {
        EvaluationCriterionType.accuracy: 1,
        EvaluationCriterionType.time: 0,
      },
      time: TimeEvaluationConfig(
        targetTime: Duration(seconds: 15),
        maximumTime: Duration(seconds: 300),
      ),
    ),
    passingCriteria: PassingCriteria(
      minimumAccuracy: 0.4,
      // maximumTime: Duration(seconds: 15),
      maximumFailures: 1,
    ),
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
      countdown: Duration(seconds: 40, milliseconds: 0),
      pauseOnExitDialog: true,
    ),
    dashboard: DashboardConfig(
      showProgress: true,
      showTimer: true,
      showRemainingAttempts: true,
      showStreak: false,
    ),
  );
}
