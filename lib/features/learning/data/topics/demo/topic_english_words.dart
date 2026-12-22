import 'package:school_tasks/features/learning/data/generation/linguistic/matching_column_element.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/memory_pair_builder.dart';
import 'package:school_tasks/features/learning/data/word_content/syllable_audio_uk.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/sources/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_board_mode.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_grid_size.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_task_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_result_kind.dart';
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

final _pairs = MemoryPairBuilder(
  bank: enWordBank,
  minPairs: 6,
  filter: WordFilter(wordLength: IntRange(min: 2, max: 7)),
  hiddenElement: MatchingColumnElement.image,
  faceFrontElement: MatchingColumnElement.word,
  faceFrontLanguage: Language.en,
  language: Language.en,
  faceBackElement: MatchingColumnElement.image,
  audioPlace: MemoryAudioPlace.faceBack,
  audioSource: MemoryAudioSource.word,
  audioLanguage: Language.en,
  syllableAudio: syllableAudioUk,
  printDiagnostics: false,
).build();

TaskPrompt _prompt(String text) => TaskPrompt(content: [TextContent(text)]);

abstract final class MemoryEndlessEn {
  static final Topic topic = Topic(
    id: 'memory_endless_en',
    taskTypeCounts: {LearningTaskType.memory: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: FixedTaskDataSource([
      MemoryTaskData(
        prompt: _prompt('Знайди пару'),
        pairPool: _pairs,
        mode: const EndlessMemoryMode(failedPairWeight: 3),
        config: const MemoryTaskConfig(
          gridSize: MemoryGridSize.size4x4,
          peekDuration: Duration(seconds: 5),
          playAudioOnReveal: false,
          replayAudioOnMatch: true,
        ),
      ),
    ]),
    help: 'Memory: нескінченна гра, рахується найкраща серія',
    evaluation: const EvaluationConfig(weights: {}),
    resultKind: TopicResultKind.streak,
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    automaticTermination: const AutomaticTerminationConfig(
      failureLimit: 3,
      pauseOnExitDialog: false,
    ),
    dashboard: const DashboardConfig(
      showProgress: false,
      showTimer: true,
      showRemainingAttempts: true,
      showStreak: true,
    ),
    layout: const TopicLayout.minimalPrompt(),
  );
}
