import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/sources/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/sources/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/layout/interaction_layout.dart';
import 'package:school_tasks/features/learning/domain/layout/prompt_layout.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_letters_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_letters_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_words_task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/key_matcher.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/keyboard_rows.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/keyboard_symbols.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

final List<FallingLettersTaskData> _typingData = [
  FallingLettersTaskData.uniform(
    prompt: const TaskPrompt(
      content: [
        TextContent('Натискай літери, що падають (чутливі до регістру)'),
      ],
    ),
    letters: ['Q', 'q', 'r', 'T'],
    repeat: 1,
    language: Language.en,
    caseSensitive: true,
    wrongCaseBehavior: WrongCaseBehavior.hint,
    // або mistake
    config: FallingLettersConfig(speed: 1),
  ),

  FallingLettersTaskData.uniform(
    prompt: const TaskPrompt(content: [TextContent('Натискай знаки')]),
    letters: [...KeyboardSymbols.digits, ...KeyboardSymbols.punctuation],
    repeat: 1,
    language: Language.en,
  ),

  FallingLettersTaskData.uniform(
    prompt: const TaskPrompt(
      content: [TextContent('Натискай літери, що падають (case insensitive)')],
    ),
    // Верхній ряд англійської розкладки, кожна літера по 2 рази.
    letters: KeyboardRows.row(Language.en, KeyboardRow.top),
    repeat: 2,
    language: Language.en,
  ),

  FallingLettersTaskData(
    prompt: const TaskPrompt(
      content: [
        TextContent(
          'Натискай літери, що падають '
          '(повторюваність кожної літери індивідуальне)',
        ),
      ],
    ),
    language: Language.en,
    displayCase: MatchingTextCase.lowercase,
    letterCounts: {'q': 3, 'g': 5, 'n': 4},
  ),
];

abstract final class TopicKeyboardTrainer {
  static final Topic topic = Topic(
    id: 'keyboard_letters',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      FixedTaskDataSource([..._typingData]),
    ]),
    help: 'Тестування тренажера клавіатури',

    evaluation: EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    layout: TopicLayout(
      promptFlex: 2,
      interactionFlex: 3,
      prompt: PromptLayout(scrollable: false),
      interaction: InteractionLayout(scrollable: false),
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
  );
}

abstract final class TopicKeyboardLanguages {
  static final Topic topicUk = _keyboardLanguage(
    'keyboard_letters_uk',
    'йцукенгшщзхїфівапролджєячсмитьбюЙЦУКЕНГШЩЗХЇФІВАПРОЛДЖЄЯЧСМИТЬБЮ',
    Language.uk,
  );

  static final Topic topicTr = _keyboardLanguage(
    'keyboard_letters_tr',
    'ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZabcçdefgğhıijklmnoöprsştuüvyz',
    Language.tr,
  );

  static final Topic topicEn = _keyboardLanguage(
    'keyboard_letters_en',
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz',
    Language.en,
  );

  static Topic _keyboardLanguage(String id, String letters, Language language) {
    return Topic(
      id: id,
      taskTypeCounts: {LearningTaskType.fallingLetters: 1},
      taskOrderMode: TaskOrderMode.deterministic,
      dataSource: CompositeTaskDataSource([
        FixedTaskDataSource([
          FallingLettersTaskData.uniform(
            prompt: TaskPrompt(
              content: [
                TextContent(
                  'Натискай найнижчу літеру, з тих, що падають (чутливі до регістру)',
                ),
              ],
            ),
            letters: letters.split(''),
            repeat: 2,
            language: language,
            caseSensitive: true,
            wrongCaseBehavior: WrongCaseBehavior.hint,
            // або mistake
            config: FallingLettersConfig(
              speed: 1.2,
              spacing: 2.5,
              startDelay: Duration(milliseconds: 500),
              floor: FallingLettersFloor.fence,
              floorHeight: 20,
              floorOverlap: 6,
            ),
          ),
        ]),
      ]),
      help: 'Тестування тренажера клавіатури',

      evaluation: EvaluationConfig(
        weights: {EvaluationCriterionType.accuracy: 1},
      ),
      layout: TopicLayout.minimalPrompt(),
      // automaticTermination: AutomaticTerminationConfig(failureLimit: 3),
      progressionMode: TopicProgressionMode.automaticWithFeedback,
      feedbackDuration: Duration(milliseconds: 1000),
      dashboard: DashboardConfig(showRemainingAttempts: true),
    );
  }
}

final FallingWordsTaskData _wordsData = FallingWordsTaskData(
  prompt: const TaskPrompt(content: [TextContent('Набирай слова, що падають')]),
  words: const ['кіт', 'собака', 'яблуко', 'добрий день', 'сонце'],
  count: 5,
  maxRepeats: 1,
  language: Language.uk,
  // config: FallingLettersConfig(speed: 0.5, secondsPerChar: 1)
);

abstract final class TopicTypeWords {
  static final Topic topic = Topic(
    id: 'keyboard_words_uk',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      FixedTaskDataSource([_wordsData]),
    ]),

    help: 'Тестування тренажера клавіатури (слова)',

    evaluation: EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    layout: TopicLayout.minimalPrompt(),
    automaticTermination: AutomaticTerminationConfig(failureLimit: 3),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
    dashboard: DashboardConfig(showRemainingAttempts: true),
  );
}
