import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/word_content/syllable_audio_uk.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank.dart';
import 'package:school_tasks/features/learning/domain/attempts/mistake_retry_config.dart';
import 'package:school_tasks/features/learning/domain/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/evaluation/passing_criteria.dart';
import 'package:school_tasks/features/learning/domain/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/interaction_layout.dart';
import 'package:school_tasks/features/learning/domain/prompt_layout.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_count_range.dart';
import 'package:school_tasks/features/learning/domain/task_data_source.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/audio_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic.dart';
import 'package:school_tasks/features/learning/domain/topic_area_order.dart';
import 'package:school_tasks/features/learning/domain/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';
import '../../domain/tasks/content/task_content.dart';
import '../../domain/tasks/interactions/selection_mode.dart';
import '../generation/grid_find_task_data_generator.dart';
import '../generation/selection_task_data_generator.dart';

abstract final class TopicLettersImageSelection {
  // 1. Просто додаєш потрібні теми в один рядок
  static final Topic topicAEIOUStart = _topicData(
    id: 'aieou_start_selection',
    source: {'А', 'Е', 'І', 'О', 'У'},
    help: 'починаються на цю букву',
    position: SyllableSearchPosition.first,
  );

  static final Topic topicAEIOUMiddle = _topicData(
    id: 'aieou_middle_selection',
    source: {'А', 'Е', 'І', 'О', 'У', 'И'},
    help: 'мають цю букву в середині слова',
    position: SyllableSearchPosition.middle,
  );

  static final Topic topicAEIOULast = _topicData(
    id: 'aieou_last_selection',
    source: {'А', 'Е', 'І', 'О', 'У', 'И'},
    help: 'мають цю букву в кінці слова',
    position: SyllableSearchPosition.last,
  );

  // 2. Спільний шаблон для всіх тем цього класу
  static Topic _topicData({
    required String id,
    required Set<String> source,
    required SyllableSearchPosition position,
    required String help,
  }) {
    return Topic(
      id: id,
      //TODO зважай на загальну кількість завдань при TaskOrderMode.deterministic
      taskTypeCounts: {LearningTaskType.selection: 3},
      taskOrderMode: TaskOrderMode.deterministic,
      dataSource: _dataGenerated(source, position),
      help: 'Слова, які $help',
      evaluation: const EvaluationConfig(
        weights: {
          EvaluationCriterionType.accuracy: 1,
          EvaluationCriterionType.time: 0,
        },
      ),
      passingCriteria: const PassingCriteria(minimumAccuracy: 0.4),
      layout: const TopicLayout(
        promptFlex: 2,
        interactionFlex: 3,
        prompt: PromptLayout(scrollable: false),
        interaction: InteractionLayout(scrollable: false),
        areaOrder: TopicAreaOrder.promptFirst,
      ),
      progressionMode: TopicProgressionMode.automaticWithFeedback,
      feedbackDuration: const Duration(milliseconds: 2000),
      automaticTermination: const AutomaticTerminationConfig(
        failureLimit: 3,
        pauseOnExitDialog: true,
      ),
      dashboard: const DashboardConfig(
        showProgress: true,
        showTimer: true,
        showRemainingAttempts: true,
        showStreak: false,
      ),
      mistakeRetry: const MistakeRetryConfig(maxRounds: 2),
    );
  }
}

TaskDataSource _dataGenerated(
  Set<String> letter,
  SyllableSearchPosition position,
) => CompositeTaskDataSource([
  FixedTaskDataSource(const []),
  GeneratedTaskDataSource([
    SelectionTaskDataGenerator(
      bank: ukWordBank,
      taskCount: 3,
      promptElement: SelectionElement.letter,
      targetParts: letter,
      textCase: MatchingTextCase.uppercase,
      syllableAudio: syllableAudioUk,
      promptAudio: SelectionAudio.syllable,
      position: position,
      allowSameWordDistractors: false,
      optionElement: SelectionElement.image,
      optionAudio: SelectionAudio.word,
      requiresConfirmation: true,
      distractorMode: SelectionDistractorMode.similar,
      printDiagnostics: false,
      countRange: const SelectionCountRange(
        optionCount: 4,
        minCorrect: 1,
        maxCorrect: 2,
      ),
    ),
  ]),
]);
