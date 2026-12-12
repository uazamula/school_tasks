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
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic.dart';
import 'package:school_tasks/features/learning/domain/topic_area_order.dart';
import 'package:school_tasks/features/learning/domain/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';
import '../generation/selection_task_data_generator.dart';

TaskDataSource _dataGenerated(String letter) => CompositeTaskDataSource([
  FixedTaskDataSource([]),
  GeneratedTaskDataSource([
    SelectionTaskDataGenerator(
      bank: ukWordBank,
      taskCount: 2,
      promptElement: SelectionElement.letter,
      targetParts: {letter},
      textCase: MatchingTextCase.uppercase,
      syllableAudio: syllableAudioUk,
      promptAudio: SelectionAudio.syllable,
      position: SyllableSearchPosition.last,
      // або any
      allowSameWordDistractors: false,
      optionElement: SelectionElement.image,
      optionAudio: SelectionAudio.word,
      requiresConfirmation: true,
      distractorMode: SelectionDistractorMode.similar,
      countRange: SelectionCountRange(
        optionCount: 4,
        minCorrect: 1,
        maxCorrect: 3,
      ),
    ),
  ]),
]);

abstract final class TopicLetter {
  static final Topic topic = Topic(
    id: 'topic_letter_a_',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: _dataGenerated('а'),
    help: 'Тестування різних типів завдань',

    evaluation: EvaluationConfig(
      weights: {
        EvaluationCriterionType.accuracy: 1,
        EvaluationCriterionType.time: 0,
      },
    ),
    passingCriteria: PassingCriteria(minimumAccuracy: 0.4),
    layout: TopicLayout(
      promptFlex: 2,
      interactionFlex: 3,
      prompt: PromptLayout(scrollable: false),
      interaction: InteractionLayout(scrollable: false),
      areaOrder: TopicAreaOrder.promptFirst,
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1500),
    automaticTermination: AutomaticTerminationConfig(
      failureLimit: 3,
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
