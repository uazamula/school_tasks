import '../attempts/mistake_retry_config.dart';
import '../evaluation/evaluation_config.dart';
import '../evaluation/passing_criteria.dart';
import '../layout/topic_layout.dart';
import '../sources/task_data_source.dart';
import '../tasks/content/audio_content.dart';
import '../tasks/learning_task_type.dart';
import '../tasks/task_order_mode.dart';
import 'automatic_termination_config.dart';
import 'dashboard_config.dart';
import 'topic_progression_mode.dart';
import 'topic_result_kind.dart';

class Topic {
  Topic({
    required this.id,
    this.taskTypeCounts,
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

  /// Скільки завдань кожного типу брати у випадковому режимі.
  /// null — усі завдання. Тип, якого немає в мапі, не береться.
  final Map<LearningTaskType, int>? taskTypeCounts;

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
