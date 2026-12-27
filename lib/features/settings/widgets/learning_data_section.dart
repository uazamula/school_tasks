import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extension.dart';
import '../../../core/preferences/preferences_provider.dart';
import '../../learning/providers/learning_results_controller.dart';

class LearningDataSection extends ConsumerWidget {
  const LearningDataSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = context.colors.error;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.delete_outline, color: color),
      title: Text(context.l10n.clearResults, style: TextStyle(color: color)),
      onTap: () => _confirmReset(context, ref),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.l10n.clearResultsTitle),
          content: Text(context.l10n.clearResultsMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.no),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.clearResultsConfirm),
            ),
          ],
        );
      },
    );

    if (shouldReset != true || !context.mounted) {
      return;
    }

    final preferences = await ref.read(appPreferencesProvider.future);

    await preferences.clearLearningData();

    ref.read(learningResultsControllerProvider.notifier).clearAll();

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.resultsCleared)));
  }
}
