import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/extensions/context_extension.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/widgets/language_flag.dart';
import '../../../l10n/app_localizations.dart';
import 'settings_widgets.dart';

class LanguageSection extends ConsumerWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Фактична мова інтерфейсу, навіть якщо її ще не обирали.
    final code = Localizations.localeOf(context).languageCode;

    return SettingsDropdown<String>(
      label: context.l10n.language,
      value: code,
      items: {
        for (final locale in AppLocalizations.supportedLocales)
          locale.languageCode: Row(
            children: [
              LanguageFlag(languageCode: locale.languageCode, height: 20),
              const SizedBox(width: 12),
              Text(
                AppConfig.languageNames[locale.languageCode] ??
                    locale.languageCode,
              ),
            ],
          ),
      },
      onSelected: (next) =>
          ref.read(localeControllerProvider.notifier).setLocale(Locale(next)),
    );
  }
}
