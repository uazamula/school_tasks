import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extension.dart';
import '../../learning/domain/evaluation/topic_result_display.dart';
import '../../learning/providers/effective_result_settings.dart';
import '../../learning/providers/topic_result_display_controller.dart';
import 'settings_widgets.dart';

class TopicResultDisplaySection extends ConsumerWidget {
  const TopicResultDisplaySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return SettingsDropdown<TopicResultDisplay>(
      label: l10n.resultDisplay,
      value: ref.watch(effectiveTopicResultDisplayProvider),
      items: {
        TopicResultDisplay.grade: Text(l10n.resultDisplayGrade),
        TopicResultDisplay.duration: Text(l10n.resultDisplayDuration),
        TopicResultDisplay.gradeAndDuration: Text(
          l10n.resultDisplayGradeAndDuration,
        ),
      },
      onSelected: (next) => ref
          .read(topicResultDisplayControllerProvider.notifier)
          .setTopicResultDisplay(next),
    );
  }
}
