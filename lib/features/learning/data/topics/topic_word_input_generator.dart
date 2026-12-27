import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/task_data/word_input_task_data.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

import '../../domain/evaluation/evaluation_criterion_type.dart';
import '../generation/linguistic/word_input_task_data_generator.dart';
import '../generation/linguistic/word_target_selector.dart';

abstract final class TopicWordInputGenerator {
  static Topic _buildTopic({required String id, required int wordLength}) {
    return Topic(
      id: id,
      taskTypeCounts: {LearningTaskType.memory: 1},
      taskOrderMode: TaskOrderMode.deterministic,
      dataSource: GeneratedTaskDataSource([
        WordInputTaskDataGenerator(
          bank: ukWordBank,
          // ваш банк слів
          taskCount: 2,
          filter: WordFilter(wordLength: IntRange.exactly(wordLength)),
          targetType: WordTargetType.imageWithAudio,
          readAloud: false,
          keyMode: WordInputKeyMode.unique,
        ),
      ]),
      help: 'WordInput: склади слово',
      evaluation: const EvaluationConfig(
        weights: {
          EvaluationCriterionType.accuracy: 1,
          EvaluationCriterionType.time: 0,
        },
      ),
      progressionMode: TopicProgressionMode.automaticWithFeedback,
      automaticTermination: const AutomaticTerminationConfig(
        failureLimit: 3,
        countdown: Duration(seconds: 300),
        pauseOnExitDialog: false,
      ),
      dashboard: const DashboardConfig(
        showProgress: true,
        showTimer: true,
        showRemainingAttempts: true,
      ),
      layout: const TopicLayout(promptFlex: 3, interactionFlex: 7),
    );
  }

  static final Topic topicEasy = _buildTopic(
    id: 'word_input_easy',
    wordLength: 4,
  );
}
