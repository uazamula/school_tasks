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

abstract final class TopicStartLetter {
  // 1. Просто додаєш потрібні теми в один рядок
  static final Topic topicA = _topicData(
    id: 'a_',
    source: 'А',
    help: 'починаються на А',
  );

  static final Topic topicE = _topicData(
    id: 'e_',
    source: 'Е',
    help: 'починаються на Е',
  );

  static final Topic topicI = _topicData(
    id: 'i_',
    source: 'І',
    help: 'починаються на І',
  );

  static final Topic topicO = _topicData(
    id: 'o_',
    source: 'О',
    help: 'починаються на О',
  );

  static final Topic topicU = _topicData(
    id: 'u_',
    source: 'У',
    help: 'починаються на У',
  );

  // 2. Спільний шаблон для всіх тем цього класу
  static Topic _topicData({
    required String id,
    required String source,
    required String help,
  }) {
    return Topic(
      id: 'topic_letter_$id',
      taskTypeCounts: const {LearningTaskType.slotAssembly: 1},
      taskOrderMode: TaskOrderMode.deterministic,
      dataSource: _dataGenerated(source),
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
      feedbackDuration: const Duration(milliseconds: 1500),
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

TaskDataSource _dataGenerated(String letter) => CompositeTaskDataSource([
  FixedTaskDataSource(const []),
  GeneratedTaskDataSource([
    SelectionTaskDataGenerator(
      bank: ukWordBank,
      taskCount: 2,
      promptElement: SelectionElement.letter,
      targetParts: {letter},
      textCase: MatchingTextCase.uppercase,
      syllableAudio: syllableAudioUk,
      promptAudio: SelectionAudio.syllable,
      position: SyllableSearchPosition.first,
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
    GridFindTaskDataGenerator(
      taskCount: 2,
      rows: 3,
      columns: 4,
      minTargets: 2,
      maxTargets: 4,
      targetHeight: 60,
      target: AudioContent.fixed(
        'assets/audio/pronunciation/${syllableAudioUk[letter.toLowerCase()]!}',
      ),
      gridTarget: TextContent(letter.toUpperCase()),
      promptText: 'Послухай і знайди всі такі літери',
      requiresConfirmation: true,
      distractors: GridFindTaskDataGenerator.letters(
        'абвгґдеєжзиіїйклмнопрстуфхцчшщьюя'
            .toUpperCase()
            .replaceAll(letter.toUpperCase(), '')
            .split('')
          ..shuffle()
          ..removeRange(32 - 28, 32),
      ),
      selectionMode: SelectionMode.multiple,
    ),
  ]),
]);

TaskDataSource _promptImageOptionsLetters(String letter) =>
    CompositeTaskDataSource([
      FixedTaskDataSource([]),
      GeneratedTaskDataSource([
        SelectionTaskDataGenerator(
          bank: ukWordBank,
          taskCount: 2,
          promptElement: SelectionElement.image,
          filter: WordFilter(wordPattern: letter),
          syllableAudio: syllableAudioUk,
          promptAudio: SelectionAudio.word,
          position: SyllableSearchPosition.first,
          optionElement: SelectionElement.letter,
          optionAudio: SelectionAudio.syllable,
          requiresConfirmation: true,
          countRange: SelectionCountRange(
            optionCount: 3,
            minCorrect: 1,
            maxCorrect: 3,
          ),
        ),
      ]),
    ]);
