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
import '../generation/task_data_generator.dart';

abstract final class TopicImageLetterSelection {
  // 1. Просто додаєш потрібні теми в один рядок
  static final Topic topicLettersStart = _topicData(
    id: 'img_prompt_letters_start_sel',
    letters: 'АЕІОУ',
    help: 'починаються на цю букву',
  );

  // 2. Спільний шаблон для всіх тем цього класу
  static Topic _topicData({
    required String id,
    required String letters,
    required String help,
  }) {
    return Topic(
      id: id,
      //TODO зважай на загальну кількість завдань
      taskTypeCounts: const {LearningTaskType.selection: 10},
      taskOrderMode: TaskOrderMode.random,
      dataSource: GeneratedTaskDataSource([
        for (final char in letters.split('')) _dataGenerated(char),
      ]),
      help: 'Слова, які $help',
      evaluation: const EvaluationConfig(
        weights: {
          EvaluationCriterionType.accuracy: 1,
          EvaluationCriterionType.time: 0,
        },
      ),
      passingCriteria: const PassingCriteria(minimumAccuracy: 0.2),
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
        failureLimit: 10,
        pauseOnExitDialog: true,
      ),
      dashboard: const DashboardConfig(
        showProgress: true,
        showTimer: true,
        showRemainingAttempts: true,
        showStreak: false,
      ),
      mistakeRetry: const MistakeRetryConfig(),
    );
  }
}

TaskDataGenerator _dataGenerated(String letter) => SelectionTaskDataGenerator(
  bank: ukWordBank,
  taskCount: 2,
  promptElement: SelectionElement.image,
  filter: WordFilter(
    syllablePattern: letter,
    position: SyllableSearchPosition.first,
  ),
  syllableAudio: syllableAudioUk,
  promptAudio: SelectionAudio.word,
  optionElement: SelectionElement.letter,
  position: SyllableSearchPosition.first,
  optionAudio: SelectionAudio.syllable,
  requiresConfirmation: true,
  distractorMode: SelectionDistractorMode.similar,
  countRange: SelectionCountRange(optionCount: 4, minCorrect: 1, maxCorrect: 3),
);
