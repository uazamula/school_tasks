import '../../domain/attempts/mistake_retry_config.dart';
import '../../domain/evaluation/evaluation_config.dart';
import '../../domain/evaluation/evaluation_criterion_type.dart';
import '../../domain/evaluation/passing_criteria.dart';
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
import 'letter_topic.dart';

abstract final class TopicLettersImageSelection {
  /// Спільний шаблон для всіх тем цього класу.
  static Topic create(LetterTopic item, {String? help}) {
    return Topic(
      id: item.id,
      taskTypeCounts: {LearningTaskType.selection: 5},
      taskOrderMode: TaskOrderMode.deterministic,
      dataSource: _dataGenerated(item),
      help: help ?? _defaultHelp(item.position),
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

  static TaskDataSource _dataGenerated(LetterTopic item) =>
      GeneratedTaskDataSource([
        SelectionTaskDataGenerator(
          bank: ukWordBank,
          taskCount: item.tasks,
          promptElement: SelectionElement.letter,
          targetParts: {item.letter},
          textCase: MatchingTextCase.uppercase,
          syllableAudio: syllableAudioUk,
          promptAudio: item.audio
              ? SelectionAudio.syllable
              : SelectionAudio.none,
          position: item.position,
          allowSameWordDistractors: false,
          optionElement: SelectionElement.image,
          optionAudio: SelectionAudio.word,
          requiresConfirmation: true,
          distractorMode: SelectionDistractorMode.similar,
          printDiagnostics: false,
          countRange: SelectionCountRange(
            optionCount: 4,
            minCorrect: 1,
            maxCorrect: item.maxCorrect,
          ),
        ),
      ]);

  static String _defaultHelp(SyllableSearchPosition position) =>
      switch (position) {
        SyllableSearchPosition.last => 'Слова, які закінчуються на цю букву',
        SyllableSearchPosition.middle => 'Слова з цією буквою в середині',
        _ => 'Слова, які починаються на цю букву',
      };
}

// static final Topic topicAEIOUMiddle = _topicData(
//   id: 'aieou_middle_selection',
//   source: {'А', 'Е', 'І', 'О', 'У', 'И'},
//   help: 'мають цю букву в середині слова',
//   position: SyllableSearchPosition.middle,
// );
//
// static final Topic topicAEIOULast = _topicData(
//   id: 'aieou_last_selection',
//   source: {'А', 'Е', 'І', 'О', 'У', 'И'},
//   help: 'мають цю букву в кінці слова',
//   position: SyllableSearchPosition.last,
// );
