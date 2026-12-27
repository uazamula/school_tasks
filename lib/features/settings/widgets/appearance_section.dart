import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extension.dart';
import '../../../core/theme/effective_theme_provider.dart';
import '../../../core/theme/theme_app_theme_choice.dart';
import '../../../core/theme/theme_controller.dart';
import 'settings_widgets.dart';

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Підписка потрібна, щоб контролер був завантажений.
    ref.watch(themeControllerProvider);
    final l10n = context.l10n;

    return SettingsDropdown<AppThemeChoice>(
      label: l10n.theme,
      value: ref.watch(effectiveThemeChoiceProvider),
      items: {
        AppThemeChoice.system: Text(l10n.system),
        AppThemeChoice.light: Text(l10n.light),
        AppThemeChoice.dark: Text(l10n.dark),
        AppThemeChoice.gentle: Text(l10n.themeGentle),
      },
      onSelected: (next) =>
          ref.read(themeControllerProvider.notifier).setThemeChoice(next),
    );
  }
}
