import 'package:flutter/material.dart';

import '../../../core/extensions/context_extension.dart';

/// Заголовок групи налаштувань.
class SettingsGroupTitle extends StatelessWidget {
  const SettingsGroupTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        text,
        style: context.textTheme.titleMedium?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Вибір зі списку на всю ширину з підписом.
class SettingsDropdown<T> extends StatelessWidget {
  const SettingsDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onSelected,
  });

  final String label;

  /// null: значення ще завантажується.
  final T? value;

  /// Значення та його вигляд, у порядку показу.
  final Map<T, Widget> items;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            isDense: true,
            items: [
              for (final entry in items.entries)
                DropdownMenuItem<T>(value: entry.key, child: entry.value),
            ],
            onChanged: value == null
                ? null
                : (next) {
                    if (next != null) onSelected(next);
                  },
          ),
        ),
      ),
    );
  }
}
