import 'package:school_tasks/features/learning/data/generation/linguistic/matching_column_element.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/memory_pair_builder.dart';
import 'package:school_tasks/features/learning/data/word_content/syllable_audio_uk.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/topic/automatic_termination_config.dart';
import 'package:school_tasks/features/learning/domain/topic/dashboard_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/sources/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_board_mode.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_card_style_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_grid_size.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_task_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/memory_task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/memory_pair.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_result_kind.dart';
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

TaskPrompt _prompt(String text) => TaskPrompt(content: [TextContent(text)]);

abstract final class MemoryEndlessParts {
  static List<MemoryPair> _buildPairs(
    IntRange wordLengthRange,
    MatchingColumnElement faceFrontElementType,
  ) {
    return MemoryPairBuilder(
      bank: ukWordBank,
      filter: WordFilter(
        wordLength: wordLengthRange,
        position: SyllableSearchPosition.first,
      ),
      hiddenElement: MatchingColumnElement.image,
      faceFrontElement: faceFrontElementType,
      faceBackElement: MatchingColumnElement.image,
      audioPlace: MemoryAudioPlace.hidden,
      audioSource: MemoryAudioSource.word,
      textCase: MatchingTextCase.uppercase,
      syllableAudio: syllableAudioUk,
      partPosition: SyllableSearchPosition.first,
      printDiagnostics: false,
    ).build();
  }

  static Topic _buildTopic({
    required String id,
    required IntRange wordLength,
    required MemoryGridSize gridSize,
    MatchingColumnElement faceFrontElementType = MatchingColumnElement.syllable,
  }) {
    return Topic(
      id: id,
      taskTypeCounts: {LearningTaskType.memory: 1},
      taskOrderMode: TaskOrderMode.deterministic,
      dataSource: FixedTaskDataSource([
        MemoryTaskData(
          prompt: _prompt('Знайди пару'),
          pairPool: _buildPairs(wordLength, faceFrontElementType),
          mode: const EndlessMemoryMode(failedPairWeight: 3),
          config: MemoryTaskConfig(
            timeoutCountsAsError: true,
            gridSize: gridSize,
            separatedZones: false,
            peekDuration: const Duration(seconds: 5),
            cardAspectRatio: 1.25,
            cardStyle: const MemoryCardStyleConfig(
              cover: MemoryCoverStyle(imagePath: 'assets/images/bark.jpg'),
            ),
          ),
        ),
      ]),
      help: 'Memory: нескінченна гра, рахується найкраща серія',
      evaluation: const EvaluationConfig(weights: {}),
      resultKind: TopicResultKind.streak,
      progressionMode: TopicProgressionMode.automaticWithFeedback,
      automaticTermination: const AutomaticTerminationConfig(
        failureLimit: 3,
        countdown: Duration(seconds: 300),
        pauseOnExitDialog: false,
      ),
      dashboard: const DashboardConfig(
        showProgress: false,
        showTimer: true,
        showRemainingAttempts: true,
        showStreak: true,
      ),
      layout: const TopicLayout(promptFlex: 1, interactionFlex: 7),
    );
  }

  static final Topic topicLetterStart = _buildTopic(
    id: 'memory_endless_letter_start_image',
    wordLength: IntRange(min: 3, max: 6),
    gridSize: MemoryGridSize.size3x2,
    faceFrontElementType: MatchingColumnElement.letter,
  );
}
