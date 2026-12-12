import 'package:school_tasks/features/learning/domain/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/passing_criteria.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/audio_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/task_data_source.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/topic_result_kind.dart';

import 'attempts/mistake_retry_config.dart';

class Topic {
  Topic({
    required this.id,
    required this.taskTypeCounts,
    required this.dataSource,
    required this.help,
    required this.evaluation,
    this.passingCriteria,
    this.layout = const TopicLayout.standard(),
    this.progressionMode = TopicProgressionMode.automatic,
    this.feedbackDuration = const Duration(milliseconds: 500),
    this.automaticTermination,
    this.taskOrderMode = TaskOrderMode.random,
    this.dashboard = const DashboardConfig(),
    this.resultKind = TopicResultKind.grade,
    this.helpAudio,
    this.helpAudioAutoplay = false,
    this.pauseTimerOnHelpAudio = true,
    this.mistakeRetry,
  }) : assert(
         resultKind != TopicResultKind.streak ||
             automaticTermination?.failureLimit != null ||
             automaticTermination?.countdown != null,
         'Streak topics need failureLimit or countdown.',
       ),
       assert(
         mistakeRetry == null || resultKind != TopicResultKind.streak,
         'Mistake retry is not supported for streak topics.',
       );

  final TopicResultKind resultKind;

  final String id;
  final Map<LearningTaskType, int> taskTypeCounts;
  final TaskDataSource dataSource;
  final String help;
  final EvaluationConfig evaluation;
  final PassingCriteria? passingCriteria;
  final TopicLayout layout;
  final TopicProgressionMode progressionMode;
  final Duration feedbackDuration;
  final AutomaticTerminationConfig? automaticTermination;
  final TaskOrderMode taskOrderMode;
  final DashboardConfig dashboard;

  /// Озвучена довідка. Якщо задана, на Dashboard з'являється кнопка.
  final AudioContent? helpAudio;

  /// Запускати довідку автоматично на старті теми.
  final bool helpAudioAutoplay;

  /// Зупиняти секундомір, поки грає довідка.
  final bool pauseTimerOnHelpAudio;

  /// Повтор завдань з помилками в кінці теми. null — вимкнено.
  final MistakeRetryConfig? mistakeRetry;
}
