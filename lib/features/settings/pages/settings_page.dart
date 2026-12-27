import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extension.dart';
import '../../../core/navigation/kids_shell_bar.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/ui/kids_ui_controller.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../widgets/appearance_section.dart';
import '../widgets/grade_scale_section.dart';
import '../widgets/kids_ui_section.dart';
import '../widgets/language_section.dart';
import '../widgets/learning_data_section.dart';
import '../widgets/reset_settings_section.dart';
import '../widgets/service_sounds_section.dart';
import '../widgets/settings_widgets.dart';
import '../widgets/topic_result_attempt_section.dart';
import '../widgets/topic_result_display_section.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const double _maxWidth = 560;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kidsUi = ref.watch(kidsUiControllerProvider).value ?? false;

    return AppScaffold(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = max(0.0, (constraints.maxWidth - _maxWidth) / 2);

          return ListView(
            padding: EdgeInsets.fromLTRB(side, 0, side, 24),
            children: [
              if (kidsUi) const SizedBox(height: KidsShellBar.height),
              Text(context.l10n.settings, style: AppTextStyles.headline),

              SettingsGroupTitle(context.l10n.sectionGeneral),
              const LanguageSection(),
              const AppearanceSection(),
              const KidsUiSection(),
              const ServiceSoundsSection(),

              const Divider(),
              SettingsGroupTitle(context.l10n.sectionResults),
              const GradeScaleSection(),
              const TopicResultDisplaySection(),
              const TopicResultAttemptSection(),

              const Divider(),
              SettingsGroupTitle(context.l10n.sectionData),
              const ResetSettingsSection(),
              const LearningDataSection(),
            ],
          );
        },
      ),
    );
  }
}
