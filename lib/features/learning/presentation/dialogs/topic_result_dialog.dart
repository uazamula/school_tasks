import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/extensions/context_extension.dart';
import '../../../../core/formatters/duration_formatter.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/attempts/topic_attempt_snapshot.dart';
import '../../domain/evaluation/grade_scale.dart';
import '../../domain/results/topic_result.dart';
import '../../domain/topic/topic.dart';
import '../../domain/topic/topic_result_kind.dart';
import '../../providers/effective_grade_scale_provider.dart';
import 'topic_evaluation_details.dart';

class TopicResultDialog extends ConsumerStatefulWidget {
  const TopicResultDialog({
    super.key,
    required this.topic,
    required this.result,
    required this.onResetResult,
  });

  final Topic topic;
  final TopicResult? result;
  final VoidCallback? onResetResult;

  @override
  ConsumerState<TopicResultDialog> createState() => _TopicResultDialogState();
}

class _TopicResultDialogState extends ConsumerState<TopicResultDialog> {
  bool _showEvaluationDetails = false;

  @override
  Widget build(BuildContext context) {
    final gradeScaleAsync = ref.watch(effectiveGradeScaleProvider);
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.result),
      content: gradeScaleAsync.when(
        loading: () => const SizedBox(
          height: 50,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) => Text(l10n.errorMessage('$error')),
        data: (scale) => _buildContent(context, scale),
      ),
      actions: [
        if (widget.result != null)
          TextButton(
            onPressed: () async {
              final shouldReset = await _confirmReset(context);

              if (shouldReset != true || !context.mounted) {
                return;
              }

              Navigator.pop(context);
              widget.onResetResult?.call();
            },
            child: Text(l10n.reset),
          ),
        TextButton(onPressed: () => context.pop(), child: Text(l10n.close)),
      ],
    );
  }

  Widget _buildContent(BuildContext context, GradeScale scale) {
    final result = widget.result;
    final l10n = context.l10n;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result == null)
            Text(
              widget.topic.resultKind == TopicResultKind.streak
                  ? l10n.topicNotPlayed
                  : '${l10n.topicNotPlayed} ${l10n.scoringRulesBelow}',
            )
          else ...[
            _buildAttemptSummary(
              context,
              title: l10n.resultAttemptCurrent,
              snapshot: result.currentAttempt,
              score: result.currentScore,
              scale: scale,
            ),
            const SizedBox(height: AppSpacing.md),
            if (result.bestAttempt != null)
              _buildAttemptSummary(
                context,
                title: l10n.resultAttemptBest,
                snapshot: result.bestAttempt!,
                score: result.bestScore,
                scale: scale,
              )
            else
              Text(l10n.noBestAttempt),
            const SizedBox(height: AppSpacing.md),
          ],
          if (widget.topic.resultKind == TopicResultKind.grade)
            TopicEvaluationDetails(
              topic: widget.topic,
              result: result,
              initiallyExpanded: _showEvaluationDetails,
              onExpansionChanged: (expanded) {
                setState(() {
                  _showEvaluationDetails = expanded;
                });
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAttemptSummary(
    BuildContext context, {
    required String title,
    required TopicAttemptSnapshot snapshot,
    required double score,
    required GradeScale scale,
  }) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final dateFormatter = DateFormat.yMd(locale.toLanguageTag()).add_Hm();
    final isStreak = snapshot.kind == TopicResultKind.streak;
    final duration =
        '${DurationFormatter.formatDetailed(context, snapshot.duration)} '
        '${l10n.secondsShort}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.dateLine(dateFormatter.format(snapshot.completedAt))),
        if (!isStreak) ...[
          Text(l10n.scoreLine(scale.formatScore(score))),
          Text(l10n.passedLine(snapshot.isPassed ? l10n.yes : l10n.no)),
          Text(l10n.tasksLine(snapshot.completedTasks, snapshot.totalTasks)),
          Text(
            l10n.accuracyLine(
              snapshot.accuracy.correct,
              snapshot.accuracy.total,
              '${(snapshot.accuracy.value * 100).toStringAsFixed(1)}%',
            ),
          ),
          Text(l10n.durationLine(duration)),
        ],
        if (isStreak || snapshot.streak != null) ...[
          Text(l10n.streakLine('${snapshot.streak}')),
          Text(l10n.pairsLine(snapshot.pairsCompleted ?? 0)),
        ],
        if (isStreak) Text(l10n.durationLine(duration)),
      ],
    );
  }

  Future<bool?> _confirmReset(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;

        return AlertDialog(
          title: Text(l10n.resetResultTitle),
          content: Text(l10n.resetResultMessage),
          actions: [
            TextButton(
              onPressed: () => context.pop(false),
              child: Text(l10n.no),
            ),
            FilledButton(
              onPressed: () => context.pop(true),
              child: Text(l10n.clearResultsConfirm),
            ),
          ],
        );
      },
    );
  }
}
