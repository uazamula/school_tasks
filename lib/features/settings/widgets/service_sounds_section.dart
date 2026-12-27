import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/context_extension.dart';
import '../providers/service_sounds_controller.dart';

class ServiceSoundsSection extends ConsumerWidget {
  const ServiceSoundsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(serviceSoundsControllerProvider).value;

    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(context.l10n.serviceSounds),
      value: enabled ?? false,
      onChanged: enabled == null
          ? null
          : (value) => ref
                .read(serviceSoundsControllerProvider.notifier)
                .setEnabled(value),
    );
  }
}
