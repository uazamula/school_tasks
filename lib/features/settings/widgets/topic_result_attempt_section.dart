import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extension.dart';
import '../../learning/domain/evaluation/topic_result_attempt.dart';
import '../../learning/providers/effective_result_settings.dart';
import '../../learning/providers/topic_result_attempt_controller.dart';
import 'settings_widgets.dart';

class TopicResultAttemptSection extends ConsumerWidget {
  const TopicResultAttemptSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return SettingsDropdown<TopicResultAttempt>(
      label: l10n.resultAttempt,
      value: ref.watch(effectiveTopicResultAttemptProvider),
      items: {
        TopicResultAttempt.current: Text(l10n.resultAttemptCurrent),
        TopicResultAttempt.best: Text(l10n.resultAttemptBest),
      },
      onSelected: (next) => ref
          .read(topicResultAttemptControllerProvider.notifier)
          .setAttempt(next),
    );
  }
}
