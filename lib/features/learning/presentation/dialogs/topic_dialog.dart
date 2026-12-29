import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extension.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/results/topic_result.dart';
import '../../domain/topic/learning_node.dart';
import '../../domain/topic/topic.dart';
import 'topic_result_dialog.dart';

class TopicDialog extends StatelessWidget {
  const TopicDialog({
    super.key,
    required this.topicNode,
    required this.topic,
    this.result,
    this.onResetResult,
  });

  final LearningNode topicNode;
  final Topic topic;
  final TopicResult? result;
  final VoidCallback? onResetResult;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(topicNode.titleKey),
      content: const SizedBox.shrink(),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () {
            Navigator.pop(context, true);
          },
          child: Text(context.l10n.start),
        ),

        const SizedBox(height: AppSpacing.sm),

        FilledButton(
          onPressed: () {
            _showResult(context);
          },
          child: Text(context.l10n.results),
        ),

        const SizedBox(height: AppSpacing.sm),

        FilledButton(
          onPressed: () {
            _showHelp(context);
          },
          child: Text(context.l10n.help),
        ),
      ],
    );
  }

  void _showHelp(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.l10n.help),
          content: Text(topic.help),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: Text(context.l10n.close),
            ),
          ],
        );
      },
    );
  }

  void _showResult(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return TopicResultDialog(
          topic: topic,
          result: result,
          onResetResult: onResetResult,
        );
      },
    );
  }
}
