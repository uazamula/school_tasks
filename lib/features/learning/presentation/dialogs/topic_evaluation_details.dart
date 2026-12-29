import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/extensions/context_extension.dart';
import '../../../../core/formatters/duration_formatter.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/attempts/topic_completion_reason.dart';
import '../../domain/evaluation/evaluation_criterion_type.dart';
import '../../domain/results/topic_result.dart';
import '../../domain/topic/topic.dart';

class TopicEvaluationDetails extends StatelessWidget {
  const TopicEvaluationDetails({
    super.key,
    required this.topic,
    required this.result,
    required this.initiallyExpanded,
    required this.onExpansionChanged,
  });

  final Topic topic;
  final TopicResult? result;
  final bool initiallyExpanded;
  final ValueChanged<bool> onExpansionChanged;

  static const _bold = TextStyle(fontWeight: FontWeight.bold);
  static const _semiBold = TextStyle(fontWeight: FontWeight.w600);

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: initiallyExpanded,
      title: Text(context.l10n.howGraded),
      onExpansionChanged: onExpansionChanged,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            bottom: AppSpacing.sm,
          ),
          child: _buildContent(context),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = context.l10n;
    final minimumAccuracy = topic.passingCriteria?.minimumAccuracy;
    final maximumPassingTime = topic.passingCriteria?.maximumTime;
    final maximumFailures = topic.passingCriteria?.maximumFailures;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.gradingSettings, style: _bold),
        const SizedBox(height: AppSpacing.xs),
        ..._buildEvaluationConfiguration(context),
        if (minimumAccuracy != null ||
            maximumPassingTime != null ||
            maximumFailures != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.passingConditions, style: _bold),
          const SizedBox(height: AppSpacing.xs),
          if (minimumAccuracy != null)
            Text(
              l10n.minAccuracyLine(_formatPercent(context, minimumAccuracy)),
            ),
          if (maximumPassingTime != null)
            Text(
              l10n.maxTimeLine(_formatDuration(context, maximumPassingTime)),
            ),
          if (maximumFailures != null)
            Text(l10n.maxFailuresLine(maximumFailures)),
        ],
        if (result != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.lastAttemptResults, style: _bold),
          const SizedBox(height: AppSpacing.xs),
          ..._buildAttemptDetails(context),
        ],
      ],
    );
  }

  List<Widget> _buildEvaluationConfiguration(BuildContext context) {
    final l10n = context.l10n;
    final evaluation = topic.evaluation;

    final accuracyWeight = evaluation.normalizedWeight(
      EvaluationCriterionType.accuracy,
    );
    final timeWeight = evaluation.normalizedWeight(
      EvaluationCriterionType.time,
    );
    final timeConfig = evaluation.time;

    final children = <Widget>[
      if (accuracyWeight > 0)
        Text(l10n.accuracyWeightLine(_formatPercent(context, accuracyWeight))),
      if (timeWeight > 0 && timeConfig != null) ...[
        Text(l10n.timeWeightLine(_formatPercent(context, timeWeight))),
        Text(
          l10n.targetTimeLine(_formatDuration(context, timeConfig.targetTime)),
        ),
        Text(
          l10n.timeLimitLine(_formatDuration(context, timeConfig.maximumTime)),
        ),
      ],
    ];

    return children.isEmpty ? [Text(l10n.noCriteria)] : children;
  }

  List<Widget> _buildAttemptDetails(BuildContext context) {
    final l10n = context.l10n;
    final snapshot = result!.currentAttempt;
    final evaluation = snapshot.evaluation;
    final minimumAccuracy = topic.passingCriteria?.minimumAccuracy;
    final maximumPassingTime = topic.passingCriteria?.maximumTime;
    final maximumFailures = topic.passingCriteria?.maximumFailures;

    final children = <Widget>[
      Text(l10n.tasksLine(snapshot.completedTasks, snapshot.totalTasks)),
      Text(
        l10n.accuracyLine(
          snapshot.accuracy.correct,
          snapshot.accuracy.total,
          _formatPercent(context, snapshot.accuracy.value),
        ),
      ),
      Text(l10n.durationLine(_formatDuration(context, snapshot.duration))),
      Text(
        l10n.completionReasonLine(
          _completionReasonLabel(context, snapshot.completionReason),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
    ];

    if (evaluation == null || evaluation.criterionResults.isEmpty) {
      children.add(Text(l10n.noEvaluationDetails));
    } else {
      children.add(Text(l10n.criteriaCalculation, style: _semiBold));
      children.add(const SizedBox(height: AppSpacing.xs));

      for (final entry in evaluation.criterionResults.entries) {
        final criterion = entry.key;
        final value = entry.value;

        children.addAll([
          Text(_criterionLabel(context, criterion), style: _semiBold),
          Text(switch (criterion) {
            EvaluationCriterionType.accuracy => l10n.actualAccuracyLine(
              _formatPercent(context, value.measurement),
            ),
            EvaluationCriterionType.time => l10n.actualTimeLine(
              _formatDuration(
                context,
                Duration(milliseconds: (value.measurement * 1000).round()),
              ),
            ),
          }),
          Text(l10n.criterionScoreLine(_formatPercent(context, value.score))),
          Text(l10n.criterionWeightLine(_formatPercent(context, value.weight))),
          Text(
            l10n.contributionLine(_formatPercent(context, value.weightedScore)),
          ),
          const SizedBox(height: AppSpacing.sm),
        ]);
      }

      children.add(
        Text(
          l10n.criteriaScoreLine(
            _formatPercent(context, evaluation.finalScore),
          ),
        ),
      );

      if (!snapshot.isPassed) children.add(Text(l10n.attemptNotPassed));
    }

    children.add(const SizedBox(height: AppSpacing.sm));
    children.add(Text(l10n.passingCheck, style: _semiBold));

    if (minimumAccuracy == null &&
        maximumPassingTime == null &&
        maximumFailures == null) {
      children.add(Text(l10n.noExtraConditions));
    }

    if (minimumAccuracy != null) {
      children.add(
        _buildConditionResult(
          context,
          label: l10n.minAccuracyLine(_formatPercent(context, minimumAccuracy)),
          passed: snapshot.accuracy.value >= minimumAccuracy,
        ),
      );
    }

    if (maximumPassingTime != null) {
      final passed =
          snapshot.duration <= maximumPassingTime &&
          !(snapshot.completionReason == TopicCompletionReason.timeExpired &&
              snapshot.duration >= maximumPassingTime);

      children.add(
        _buildConditionResult(
          context,
          label: l10n.maxTimeLine(_formatDuration(context, maximumPassingTime)),
          passed: passed,
        ),
      );
    }

    if (maximumFailures != null) {
      children.add(
        _buildConditionResult(
          context,
          label: l10n.maxFailuresActualLine(
            maximumFailures,
            snapshot.failureCount,
          ),
          passed: snapshot.failureCount < maximumFailures,
        ),
      );
    }

    return children;
  }

  Widget _buildConditionResult(
    BuildContext context, {
    required String label,
    required bool passed,
  }) {
    final status = passed
        ? context.l10n.conditionMet
        : context.l10n.conditionNotMet;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            passed ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 18,
            color: passed ? Colors.green : Colors.red,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text('$label: $status')),
        ],
      ),
    );
  }

  String _criterionLabel(
    BuildContext context,
    EvaluationCriterionType criterion,
  ) {
    return switch (criterion) {
      EvaluationCriterionType.accuracy => context.l10n.criterionAccuracy,
      EvaluationCriterionType.time => context.l10n.criterionTime,
    };
  }

  String _completionReasonLabel(
    BuildContext context,
    TopicCompletionReason reason,
  ) {
    final l10n = context.l10n;

    return switch (reason) {
      TopicCompletionReason.completed => l10n.reasonCompleted,
      TopicCompletionReason.timeExpired => l10n.timeExpiredTitle,
      TopicCompletionReason.failureLimitReached => l10n.reasonFailureLimit,
      TopicCompletionReason.elementReachedEdge => l10n.reasonEdge,
      TopicCompletionReason.quit => l10n.reasonQuit,
    };
  }

  String _formatDuration(BuildContext context, Duration duration) {
    return '${DurationFormatter.formatDetailed(context, duration)} '
        '${context.l10n.secondsShort}';
  }

  String _formatPercent(BuildContext context, double value) {
    final locale = Localizations.localeOf(context);

    final formatter = NumberFormat.decimalPattern(locale.toLanguageTag())
      ..minimumFractionDigits = 1
      ..maximumFractionDigits = 1;

    return '${formatter.format(value * 100)}%';
  }
}
