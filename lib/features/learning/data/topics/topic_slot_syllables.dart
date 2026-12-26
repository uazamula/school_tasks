import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/word_content/syllable_audio_uk.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/attempts/mistake_retry_config.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/target_content.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/evaluation/passing_criteria.dart';
import 'package:school_tasks/features/learning/domain/layout/interaction_layout.dart';
import 'package:school_tasks/features/learning/domain/layout/prompt_layout.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/slot_assembly_interaction_mode.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_area_order.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';
import '../../domain/task_data/slot_assembly_ui_config.dart';
import '../generation/linguistic/slot_assembly_task_data_generator.dart';
import '../generation/task_data_generator.dart';

abstract final class TopicSlotSyllables {
  // 1. Просто додаєш потрібні теми в один рядок
  static final Topic topicLetterB = _topicData(
    id: 'slot_syllable_b',
    syllablePattern: '*б',
    help: 'починаються на цей склад',
  );

  // 2. Спільний шаблон для всіх тем цього класу
  static Topic _topicData({
    required String id,
    required String syllablePattern,
    required String help,
  }) {
    return Topic(
      id: id,
      //TODO зважай на загальну кількість завдань
      // taskTypeCounts: const {LearningTaskType.slotAssembly: 5},
      taskOrderMode: TaskOrderMode.random,
      dataSource: GeneratedTaskDataSource([_dataGenerated(syllablePattern)]),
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
      progressionMode: TopicProgressionMode.manual,
      feedbackDuration: const Duration(milliseconds: 1000),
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
      mistakeRetry: const MistakeRetryConfig(maxRounds: 3),
    );
  }
}

TaskDataGenerator _dataGenerated(String syllablePattern) =>
    SlotAssemblyTaskDataGenerator(
      bank: ukWordBank,
      taskCount: 5,
      wrongAnswerCount: 4,
      targetType: SlotAssemblyTargetType.imageWithAudio,
      unit: SlotAssemblyUnit.syllable,
      filter: WordFilter(
        wordLength: IntRange(min: 2, max: 6),
        syllablePattern: syllablePattern,
        position: SyllableSearchPosition.first,
      ),
      readAloud: true,
      targetFrame: TargetFrame.cube,
      matchDistractorLength: true,
      requiresSequentialSelection: true,
      interactionMode: DragToSlotInteractionMode(dragScale: 1.0),
      syllableAudio: syllableAudioUk,
      textCase: MatchingTextCase.uppercase,
      uiConfig: SlotAssemblyUiConfig(
        slotMinWidth: 24,
        slotMatchesBubble: true,
        bubbleHeight: 66,
        bubbleFontSizeFactor: 1.8,
        slotWidthMode: SlotWidthMode.perCorrectAnswer,
        bubbleExpandsHorizontally: true,
      ),
    );
