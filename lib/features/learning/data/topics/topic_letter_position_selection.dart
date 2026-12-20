import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/generation/task_data_generator.dart';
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

abstract final class TopicLettersPositionSelection {
  static final Topic topicAEIOUYPosSel = _topicData(
    id: 'aieouy_pos_selection',
    letters: 'АЕИІОУ',
    help: 'мають цю букву',
  );

  // 2. Спільний шаблон для всіх тем цього класу
  static Topic _topicData({
    required String id,
    required String letters,
    required String help,
  }) {
    return Topic(
      id: id,
      taskTypeCounts: const {LearningTaskType.positionSelection: 12},
      taskOrderMode: TaskOrderMode.random,
      dataSource: GeneratedTaskDataSource([
        for (final char in letters.split('')) _dataGenerated(char, letters),
      ]),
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

TaskDataGenerator _dataGenerated(String letter, String distractors) =>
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
        distractors.toUpperCase().replaceAll(letter.toUpperCase(), '').split('')
          ..shuffle()
          ..removeRange(distractors.length - 2, distractors.length - 1),
      ),
      selectionMode: SelectionMode.multiple,
    );
