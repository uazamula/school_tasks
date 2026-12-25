import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_column_element.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/syllable_matching_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/word_content/syllable_audio_uk.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/sources/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/evaluation/passing_criteria.dart';
import 'package:school_tasks/features/learning/domain/task_data/matching_button_config.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

abstract final class MatchingParts {
  static final Topic topicLetterStart = Topic(
    id: 'matching_letter_start',
    taskTypeCounts: {LearningTaskType.matching: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      GeneratedTaskDataSource([
        SyllableMatchingTaskDataGenerator(
          bank: ukWordBank,
          taskCount: 3,
          pairCount: 4,
          filter: WordFilter(
            position: SyllableSearchPosition.first,
            //   imageAspect: ImageAspect.square
          ),
          language: Language.uk,

          leftColumnElement: MatchingColumnElement.letter,
          leftColumnAudio: MatchingColumnAudio.none,

          rightColumnElement: MatchingColumnElement.image,
          rightColumnAudio: MatchingColumnAudio.word,
          partPosition: SyllableSearchPosition.first,
          textCase: MatchingTextCase.uppercase,
          syllableAudio: syllableAudioUk,
          swapColumns: true,
          buttonConfig: MatchingButtonConfig(
            fontSize: 60,
            buttonWidth: 160,
            buttonHeight: 140,
            spacing: 6,
            lightBackgroundColor: const Color(0xFFE0E0E0),
            darkBackgroundColor: const Color(0xFF424242),
          ),
        ),
      ]),
    ]),
    help: 'Зістав пари',
    evaluation: EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    passingCriteria: PassingCriteria(minimumAccuracy: 0.2),
    layout: TopicLayout(promptFlex: 1, interactionFlex: 8),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
    automaticTermination: AutomaticTerminationConfig(
      failureLimit: 3,
      countdown: Duration(seconds: 60, milliseconds: 0),
      pauseOnExitDialog: true,
    ),
    dashboard: DashboardConfig(showRemainingAttempts: true),
  );
}
