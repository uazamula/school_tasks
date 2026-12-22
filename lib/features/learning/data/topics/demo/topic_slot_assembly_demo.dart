import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/slot_assembly_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/word_content/syllable_audio_uk.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/sources/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/sources/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_letters_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/slot_assembly_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_data/slot_assembly_ui_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/audio_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/target_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/slot_assembly_interaction_mode.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

final letterGenerator1 = SlotAssemblyTaskDataGenerator(
  bank: ukEnTrWordBank,
  taskCount: 1,
  wrongAnswerCount: 4,
  language: Language.uk,
  targetLanguage: Language.tr,
  targetType: SlotAssemblyTargetType.wordWithAudio,
  unit: SlotAssemblyUnit.letter,
  filter: WordFilter(allowedChars: {'з', 'р', 'и', 'б', 'а', 'т', 'в'}),
  requiresSequentialSelection: true,
  interactionMode: PressForSlotInteractionMode(
    fallingElementsEnabled: true,
    flightAnimationEnabled: true,
    floor: FallingLettersFloor.spikes,
    keyboard: SlotAssemblyKeyboardConfig(language: Language.uk),
  ),
  uiConfig: SlotAssemblyUiConfig(
    slotMinWidth: 24,
    slotWidthMode: SlotWidthMode.growing,
  ),
);

final letterGenerator2 = SlotAssemblyTaskDataGenerator(
  bank: ukEnTrWordBank,
  taskCount: 1,
  wrongAnswerCount: 4,
  language: Language.uk,
  targetLanguage: Language.tr,
  targetType: SlotAssemblyTargetType.wordWithAudio,
  unit: SlotAssemblyUnit.letter,
  filter: WordFilter(excludedChars: {'з', 'р'}),
  requiresSequentialSelection: true,
);

// Бачимо турецьке слово й чуємо його, складаємо українське:
final slotAtdGenerator1 = SlotAssemblyTaskDataGenerator(
  bank: ukEnTrWordBank,
  taskCount: 1,
  wrongAnswerCount: 10,
  language: Language.uk,
  targetLanguage: Language.tr,
  targetType: SlotAssemblyTargetType.wordWithAudio,
  syllableAudio: syllableAudioUk,
  printDiagnostics: false,
  requiresSequentialSelection: false,
  interactionMode: PressForSlotInteractionMode(
    fallingElementsEnabled: true,
    flightAnimationEnabled: true,
  ),
  uiConfig: SlotAssemblyUiConfig(bubbleExpandsHorizontally: true),
);

final _path = 'assets/audio/pronunciation/';

final List<TaskData> _slotAssemblyWord = [
  SlotAssemblyTaskData(
    prompt: _prompt('Склади слово РИБА'),
    correctAnswers: [TextContent('РИ'), TextContent('БА')],
    wrongAnswers: [],
    wrongAnswerCount: 0,
  ),
  SlotAssemblyTaskData(
    prompt: _prompt('Склади слово РИБА'),
    correctAnswers: [TextContent('РИ'), TextContent('БА')],
    wrongAnswers: [TextContent('РУ')],
    wrongAnswerCount: 0,
    interactionMode: PressForSlotInteractionMode(
      fallingElementsEnabled: true,
      flightAnimationEnabled: false,
      floor: FallingLettersFloor.fence,
    ),
  ),
  SlotAssemblyTaskData(
    prompt: _prompt('Набери на клавіатурі слово РИБА'),
    correctAnswers: [
      TextContent('РИ', audio: AudioContent.fixed('${_path}uk_ry.mp3')),
      TextContent('БА', audio: AudioContent.fixed('${_path}uk_ba.mp3')),
    ],
    wrongAnswers: [],
    wrongAnswerCount: 0,
    interactionMode: PressForSlotInteractionMode(
      fallingElementsEnabled: true,
      flightAnimationEnabled: true,
      keyboard: SlotAssemblyKeyboardConfig(language: Language.uk),
    ),
    requiresSequentialSelection: true,
  ),

  SlotAssemblyTaskData(
    prompt: _prompt('Набери на клавіатурі слово РИБА'),
    correctAnswers: [
      TextContent('РИБА', audio: AudioContent.fixed('${_path}uk_ryba.mp3')),
    ],
    wrongAnswers: [
      TextContent('КОЗА', audio: AudioContent.fixed('${_path}uk_koza.mp3')),
    ],
    wrongAnswerCount: 1,
    interactionMode: PressForSlotInteractionMode(
      fallingElementsEnabled: false,
      flightAnimationEnabled: true,
      keyboard: SlotAssemblyKeyboardConfig(language: Language.uk),
    ),
    requiresSequentialSelection: true,
  ),

  SlotAssemblyTaskData(
    prompt: _prompt('Набери на клавіатурі слово ЛЕЛЕКА'),
    correctAnswers: [
      TextContent('ЛЕ', audio: AudioContent.fixed('${_path}uk_le.mp3')),
      TextContent('ЛЕ', audio: AudioContent.fixed('${_path}uk_le.mp3')),
      TextContent('КА', audio: AudioContent.fixed('${_path}uk_ka.mp3')),
    ],
    wrongAnswers: [
      TextContent('КО', audio: AudioContent.fixed('${_path}uk_ko.mp3')),
    ],
    wrongAnswerCount: 1,
    interactionMode: PressForSlotInteractionMode(
      fallingElementsEnabled: false,
      flightAnimationEnabled: true,
      keyboard: SlotAssemblyKeyboardConfig(language: Language.uk),
    ),
    requiresSequentialSelection: true,
  ),

  SlotAssemblyTaskData(
    prompt: TaskPrompt(
      content: [TextContent('Склади слово')],
      target: TargetContent(
        target: ImageContent(
          'assets/images/fish.png',
          audio: AudioContent.fixed('${_path}uk_ryba.mp3'),
        ),
        effect: const TargetEffectConfig(type: TargetEffectType.saturation),
      ),
    ),
    correctAnswers: [
      TextContent('РИ', audio: AudioContent.fixed('${_path}uk_ry.mp3')),
      TextContent('БА', audio: AudioContent.fixed('${_path}uk_ryba.mp3')),
    ],
    wrongAnswers: [],
    wrongAnswerCount: 0,
    requiresSequentialSelection: false,
    uiConfig: SlotAssemblyUiConfig(
      bubbleExpandsHorizontally: true,
      bubbleWidthMode: SlotAssemblyBubbleWidthMode.uniform,
      emptySlotText: '*',
      slotWidthMode: SlotWidthMode.growing,
      // showSlotHints: true
    ),

    interactionMode: PressForSlotInteractionMode(
      fallingElementsEnabled: false,
      flightAnimationEnabled: true,
    ),
  ),
];

TaskPrompt _prompt(String text) => TaskPrompt(content: [TextContent(text)]);

abstract final class SlotAssemblyDemo {
  static final Topic topic = Topic(
    id: 'slot_assembly_demo',
    taskTypeCounts: {LearningTaskType.memory: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      GeneratedTaskDataSource([letterGenerator1, letterGenerator2]),
      FixedTaskDataSource([..._slotAssemblyWord]),
      GeneratedTaskDataSource([slotAtdGenerator1]),
    ]),
    help: 'Memory: скінченна дошка',
    evaluation: const EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    automaticTermination: const AutomaticTerminationConfig(failureLimit: 5),
    dashboard: const DashboardConfig(showRemainingAttempts: true),
    layout: const TopicLayout.minimalPrompt(),
  );
}
