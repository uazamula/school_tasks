import '../evaluation/accuracy_result.dart';
import '../evaluation/evaluation_result.dart';
import '../topic/topic_result_kind.dart';

class TopicAttemptResult {
  const TopicAttemptResult({
    required this.totalTasks,
    required this.completedTasks,
    required this.accuracy,
    required this.duration,
    this.evaluation,
    this.streak,
    this.pairsCompleted,
    this.kind = TopicResultKind.grade,
  });

  /// Найкраща серія за спробу (лише для streak-тем).
  final int? streak;
  final int? pairsCompleted;

  final int totalTasks;
  final int completedTasks;
  final AccuracyResult accuracy;
  final Duration duration;

  final EvaluationResult? evaluation;

  bool get isFinished => completedTasks == totalTasks;

  double get score => accuracy.value;
  final TopicResultKind kind;
}
