import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/extensions/context_extension.dart';
import '../../../core/ui/kids_ui_controller.dart';

class KidsUiSection extends ConsumerWidget {
  const KidsUiSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Перемикач можна сховати програмно.
    if (!AppConfig.kidsUiSwitchVisible) return const SizedBox.shrink();

    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(context.l10n.kidsUiTitle),
      subtitle: Text(context.l10n.kidsUiSubtitle),
      value: ref.watch(kidsUiControllerProvider).value ?? false,
      onChanged: (value) =>
          ref.read(kidsUiControllerProvider.notifier).setEnabled(value),
    );
  }
}
