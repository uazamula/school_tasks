import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extension.dart';
import '../../learning/domain/evaluation/grade_scale.dart';
import '../../learning/providers/effective_grade_scale_provider.dart';
import '../../learning/providers/grade_scale_controller.dart';
import 'settings_widgets.dart';

class GradeScaleSection extends ConsumerWidget {
  const GradeScaleSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return SettingsDropdown<GradeScale>(
      label: l10n.gradeScale,
      value: ref.watch(effectiveGradeScaleProvider).value,
      items: {
        GradeScale.hundred: Text(l10n.gradeScaleHundred),
        GradeScale.twelve: Text(l10n.gradeScaleTwelve),
        GradeScale.visual: Text(l10n.gradeScaleVisual),
        GradeScale.emoji: Text(l10n.gradeScaleEmoji),
      },
      onSelected: (next) =>
          ref.read(gradeScaleControllerProvider.notifier).setGradeScale(next),
    );
  }
}
