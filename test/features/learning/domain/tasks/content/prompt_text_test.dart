import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/prompts.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/l10n/app_localizations.dart';

void main() {
  test('умова перекладається потрібною мовою', () {
    const content = PromptTextContent(Prompts.buildWord);

    expect(
      content.resolve(lookupAppLocalizations(const Locale('uk'))),
      'Склади слово',
    );
    expect(
      content.resolve(lookupAppLocalizations(const Locale('en'))),
      'Build the word',
    );
  });
}
