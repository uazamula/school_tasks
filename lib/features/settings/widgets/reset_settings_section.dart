import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extension.dart';
import '../../../core/preferences/preferences_provider.dart';
import '../../../core/theme/theme_controller.dart';
import '../../learning/providers/grade_scale_controller.dart';
import '../../learning/providers/topic_result_attempt_controller.dart';
import '../../learning/providers/topic_result_display_controller.dart';
import '../providers/service_sounds_controller.dart';

class ResetSettingsSection extends ConsumerWidget {
  const ResetSettingsSection({super.key});

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.resetSettingsTitle),
        content: Text(context.l10n.resetSettingsMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.restore),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final preferences = await ref.read(appPreferencesProvider.future);
    await preferences.resetUiSettings();

    // Контролери перечитують сховище й повертаються до профілю.
    ref.invalidate(themeControllerProvider);
    ref.invalidate(gradeScaleControllerProvider);
    ref.invalidate(topicResultAttemptControllerProvider);
    ref.invalidate(topicResultDisplayControllerProvider);
    ref.invalidate(serviceSoundsControllerProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.restore),
      title: Text(context.l10n.resetSettings),
      onTap: () => _reset(context, ref),
    );
  }
}
