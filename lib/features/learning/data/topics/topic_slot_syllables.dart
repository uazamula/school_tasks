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
  static final Topic topicLetterB = _topicData(
    id: 'slot_syllable_b',
    syllablePattern: 'б?',
    position: SyllableSearchPosition.first,
    wordLengthRange: IntRange(min: 2, max: 6),
    help: 'починаються на цей склад',
  );

  static final Topic topic3LetterWord = _topicData(
    id: 'slot_syllable_3l_word',
    syllablePattern: '?',
    position: SyllableSearchPosition.any,
    wordLengthRange: IntRange(min: 3, max: 3),
    wrongAnswerCount: 0,
    showSlotHints: true,
    requiresSequentialSelection: false,
    help: 'починаються на цей склад',
  );

  // 2. Спільний шаблон для всіх тем цього класу
  static Topic _topicData({
    required String id,
    required String syllablePattern,
    required String help,
    required SyllableSearchPosition position,
    required IntRange wordLengthRange,
    int wrongAnswerCount = 4,
    bool showSlotHints = false,
    bool requiresSequentialSelection = true,
  }) {
    return Topic(
      id: id,
      //TODO зважай на загальну кількість завдань
      // taskTypeCounts: const {LearningTaskType.slotAssembly: 5},
      taskOrderMode: TaskOrderMode.random,
      dataSource: GeneratedTaskDataSource([
        _dataGenerated(
          syllablePattern,
          position,
          wordLengthRange,
          wrongAnswerCount,
          showSlotHints,
          requiresSequentialSelection,
        ),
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

TaskDataGenerator _dataGenerated(
  String syllablePattern,
  SyllableSearchPosition position,
  IntRange wordLengthRange,
  int wrongAnswerCount,
  bool showSlotHints,
  bool requiresSequentialSelection,
) => SlotAssemblyTaskDataGenerator(
  bank: ukWordBank,
  taskCount: 7,
  wrongAnswerCount: wrongAnswerCount,
  targetType: SlotAssemblyTargetType.imageWithAudio,
  unit: SlotAssemblyUnit.syllable,
  filter: WordFilter(
    wordLength: wordLengthRange,
    syllablePattern: syllablePattern,
    position: position,
  ),
  readAloud: true,
  targetFrame: TargetFrame.cube,
  matchDistractorLength: true,
  requiresSequentialSelection: requiresSequentialSelection,
  interactionMode: DragToSlotInteractionMode(dragScale: 1.0),
  syllableAudio: syllableAudioUk,
  textCase: MatchingTextCase.uppercase,
  uiConfig: SlotAssemblyUiConfig(
    slotMinWidth: 24,
    slotMatchesBubble: true,
    bubbleHeight: 66,
    bubbleFontSizeFactor: 2.4,
    slotWidthMode: SlotWidthMode.perCorrectAnswer,
    bubbleExpandsHorizontally: true,
    showSlotHints: showSlotHints,
  ),
);
