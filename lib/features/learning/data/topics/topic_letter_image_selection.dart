import '../../domain/attempts/mistake_retry_config.dart';
import '../../domain/evaluation/evaluation_config.dart';
import '../../domain/evaluation/evaluation_criterion_type.dart';
import '../../domain/evaluation/passing_criteria.dart';
import '../../domain/sources/composite_task_data_source.dart';
import '../../domain/sources/fixed_task_data_source.dart';
import '../../domain/sources/task_data_source.dart';
import '../../domain/task_data/selection_count_range.dart';
import '../../domain/tasks/learning_task_type.dart';
import '../../domain/tasks/task_order_mode.dart';
import '../../domain/topic/automatic_termination_config.dart';
import '../../domain/topic/dashboard_config.dart';
import '../../domain/topic/topic.dart';
import '../../domain/topic/topic_progression_mode.dart';
import '../../domain/word_content/syllable_search_position.dart';
import '../generation/generated_task_data_source.dart';
import '../generation/linguistic/matching_text_case.dart';
import '../generation/selection_task_data_generator.dart';
import '../word_content/syllable_audio_uk.dart';
import '../word_content/word_bank_data.dart';

abstract final class TopicLettersImageSelection {
  // 1. Просто додаєш потрібні теми в один рядок
  static final Topic topicAStart = _topicData(
    id: 'a_start_selection',
    source: {'А'},
    help: 'починаються на цю букву',
    position: SyllableSearchPosition.first,
  );
  static final Topic topicEStart = _topicData(
    id: 'e_start_selection',
    source: {'Е'},
    help: 'починаються на цю букву',
    position: SyllableSearchPosition.first,
    taskCount: 4,
    maxCountCorrect: 1,
  );
  static final Topic topicIStart = _topicData(
    id: 'i_start_selection',
    source: {'І'},
    help: 'починаються на цю букву',
    position: SyllableSearchPosition.first,
  );
  static final Topic topicOStart = _topicData(
    id: 'o_start_selection',
    source: {'О'},
    help: 'починаються на цю букву',
    position: SyllableSearchPosition.first,
  );
  static final Topic topicUStart = _topicData(
    id: 'u_start_selection',
    source: {'У'},
    help: 'починаються на цю букву',
    position: SyllableSearchPosition.first,
    taskCount: 4,
    maxCountCorrect: 1,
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
    int taskCount = 7,
    int maxCountCorrect = 2,
  }) {
    return Topic(
      id: id,
      //TODO зважай на загальну кількість завдань при TaskOrderMode.deterministic
      taskTypeCounts: {LearningTaskType.selection: 5},
      taskOrderMode: TaskOrderMode.deterministic,
      dataSource: _dataGenerated(source, position, taskCount, maxCountCorrect),
      help: 'Слова, які $help',
      evaluation: const EvaluationConfig(
        weights: {
          EvaluationCriterionType.accuracy: 1,
          EvaluationCriterionType.time: 0,
        },
      ),
      passingCriteria: const PassingCriteria(minimumAccuracy: 0.2),
      progressionMode: TopicProgressionMode.automaticWithFeedback,
      feedbackDuration: const Duration(milliseconds: 2000),
      automaticTermination: const AutomaticTerminationConfig(failureLimit: 3),
      dashboard: const DashboardConfig(showRemainingAttempts: true),
      mistakeRetry: const MistakeRetryConfig(maxRounds: 3),
    );
  }
}

TaskDataSource _dataGenerated(
  Set<String> letter,
  SyllableSearchPosition position,
  int taskCount,
  int maxCountCorrect,
) => CompositeTaskDataSource([
  FixedTaskDataSource(const []),
  GeneratedTaskDataSource([
    SelectionTaskDataGenerator(
      bank: ukWordBank,
      taskCount: taskCount,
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
      countRange: SelectionCountRange(
        optionCount: 4,
        minCorrect: 1,
        maxCorrect: maxCountCorrect,
      ),
    ),
  ]),
]);
