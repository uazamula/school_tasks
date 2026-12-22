import 'package:school_tasks/core/theme/app_text_styles.dart';
import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_column_element.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/memory_pair_builder.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/slot_assembly_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/syllable_matching_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/word_content/syllable_audio_tr.dart';
import 'package:school_tasks/features/learning/data/word_content/syllable_audio_uk.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/sources/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/sources/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_card_style_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_grid_size.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_task_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_task_data.dart';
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
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

final pairs1 = MemoryPairBuilder(
  bank: ukEnTrWordBank,
  minPairs: 3,
  filter: WordFilter(wordPattern: '*k*', position: SyllableSearchPosition.any),
  language: Language.tr,
  hiddenElement: MatchingColumnElement.word,
  faceFrontElement: MatchingColumnElement.word,
  faceBackElement: MatchingColumnElement.word,
  faceFrontLanguage: Language.uk,
  audioLanguage: Language.tr,
  audioPlace: MemoryAudioPlace.hidden,
  audioSource: MemoryAudioSource.word,
  syllableAudio: syllableAudioUk,
  //todo зробити false, щоб не виводило в консоль
  printDiagnostics: false,
).build();
final pairs2 = MemoryPairBuilder(
  bank: ukEnTrWordBank,
  minPairs: 5,
  language: Language.uk,
  hiddenElement: MatchingColumnElement.word,
  faceFrontElement: MatchingColumnElement.word,
  faceBackElement: MatchingColumnElement.image,
  faceFrontLanguage: Language.en,
  audioSource: MemoryAudioSource.none,
  syllableAudio: syllableAudioUk,
  //todo зробити false, щоб не виводило в консоль
  printDiagnostics: false,
).build();

final memoryTaskData1 = MemoryTaskData(
  prompt: _prompt('Знайди пару'),
  pairPool: pairs1,
  config: const MemoryTaskConfig(
    gridSize: MemoryGridSize.size3x2,
    replayAudioOnMatch: true,
    cardAspectRatio: 1,
    cardStyle: MemoryCardStyleConfig(
      // cover: MemoryCoverStyle(),
      front: MemoryFaceStyle(textStyle: AppTextStyles.headline),
    ),
  ),
);

final memoryTaskData2 = MemoryTaskData(
  prompt: _prompt('Знайди пару'),
  pairPool: [...pairs2],
  config: const MemoryTaskConfig(
    gridSize: MemoryGridSize.size2x2,
    replayAudioOnMatch: true,
    cardAspectRatio: 1,
    cardStyle: MemoryCardStyleConfig(
      // cover: MemoryCoverStyle(),
      front: MemoryFaceStyle(textStyle: AppTextStyles.headline),
    ),
  ),
);

final sMatchingTDGenerator1 = SyllableMatchingTaskDataGenerator(
  bank: ukEnTrWordBank,
  taskCount: 1,
  pairCount: 4,
  language: Language.uk,
  leftColumnElement: MatchingColumnElement.word,
  rightColumnElement: MatchingColumnElement.word,
  rightColumnLanguage: Language.tr,
  rightColumnAudio: MatchingColumnAudio.word,
  printDiagnostics: false,
);

final sMatchingTDGenerator2 = SyllableMatchingTaskDataGenerator(
  bank: ukEnTrWordBank,
  taskCount: 1,
  pairCount: 3,
  language: Language.uk,
  leftColumnElement: MatchingColumnElement.word,
  leftColumnAudio: MatchingColumnAudio.word,
  leftAudioLanguage: Language.tr,
  rightColumnElement: MatchingColumnElement.image,
  printDiagnostics: false,
);

final sMatchingTDGenerator3 = SyllableMatchingTaskDataGenerator(
  bank: ukEnTrWordBank,
  taskCount: 1,
  pairCount: 2,
  language: Language.tr,
  leftColumnElement: MatchingColumnElement.none,
  leftColumnAudio: MatchingColumnAudio.word,
  rightColumnLanguage: Language.uk,
  rightColumnElement: MatchingColumnElement.word,
  rightColumnAudio: MatchingColumnAudio.none,
  rightAudioLanguage: Language.uk,
  printDiagnostics: true,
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
//Бачимо українське слово, а чуємо турецьке, складаємо українське:
final slotAtdGenerator2 = SlotAssemblyTaskDataGenerator(
  bank: ukEnTrWordBank,
  taskCount: 1,
  wrongAnswerCount: 3,
  language: Language.uk,
  targetAudioLanguage: Language.tr,
  targetType: SlotAssemblyTargetType.wordWithAudio,
  syllableAudio: syllableAudioUk,
  filter: WordFilter(wordLength: IntRange(min: 5, max: 8)),
  interactionMode: DragToSlotInteractionMode(dragScale: 1.2),
  uiConfig: SlotAssemblyUiConfig(
    bubbleExpandsHorizontally: true,
    bubbleFontSizeFactor: 1.9,
  ),
);

//Бачимо українське слово, а чуємо і складаємо турецьке:
final slotAtdGenerator3 = SlotAssemblyTaskDataGenerator(
  bank: ukEnTrWordBank,
  taskCount: 1,
  wrongAnswerCount: 3,
  language: Language.tr,
  targetLanguage: Language.uk,
  targetAudioLanguage: Language.tr,
  targetType: SlotAssemblyTargetType.wordWithAudio,
  syllableAudio: syllableAudioTr,
  filter: WordFilter(wordLength: IntRange(min: 5, max: 8)),
  interactionMode: PressForSlotInteractionMode(flightAnimationEnabled: true),
  uiConfig: SlotAssemblyUiConfig(
    bubbleExpandsHorizontally: true,
    bubbleWidthMode: SlotAssemblyBubbleWidthMode.uniform,
  ),
);
final _path = 'assets/audio/pronunciation/';

final List<TaskData> _slotAssemblyWord = [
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

abstract final class MemoryLanguagesDemo {
  static final Topic topic = Topic(
    id: 'languages_memory',
    taskTypeCounts: {LearningTaskType.memory: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      FixedTaskDataSource([..._slotAssemblyWord]),
      GeneratedTaskDataSource([
        slotAtdGenerator1,
        slotAtdGenerator2,
        slotAtdGenerator3,
        sMatchingTDGenerator1,
        sMatchingTDGenerator2,
        sMatchingTDGenerator3,
      ]),
      FixedTaskDataSource([memoryTaskData1, memoryTaskData2]),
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
