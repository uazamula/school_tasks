import '../../../domain/evaluation/evaluation_config.dart';
import '../../../domain/evaluation/evaluation_criterion_type.dart';
import '../../../domain/layout/topic_layout.dart';
import '../../../domain/sources/fixed_task_data_source.dart';
import '../../../domain/task_data/task_data.dart';
import '../../../domain/task_data/word_input_task_data.dart';
import '../../../domain/tasks/content/audio_content.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../../../domain/tasks/content/task_prompt.dart';
import '../../../domain/tasks/learning_task_type.dart';
import '../../../domain/tasks/task_order_mode.dart';
import '../../../domain/topic/topic.dart';
import '../../../domain/topic/topic_progression_mode.dart';

final List<TaskData> wordInputFixed = [
  WordInputTaskData(
    prompt: TaskPrompt(
      content: [
        TextContent('Що зображено на картинці?'),
        EmojiContent(
          '🧈',
          audio: AudioContent.fixed('assets/audio/pronunciation/uk_maslo.mp3'),
        ),
      ],
    ),
    answerLetters: ['м', 'а', 'с', 'л', 'о'],
    distractorPool: ['у', 'а', 'е', 'о'],
    keyMode: WordInputKeyMode.unique,
  ),
  WordInputTaskData(
    prompt: TaskPrompt(
      content: [
        TextContent('Що зображено на картинці?'),
        ImageContent(
          'assets/images/porridge.png',
          audio: AudioContent.fixed('assets/audio/pronunciation/uk_kasha.mp3'),
        ),
      ],
    ),
    answerLetters: ['к', 'а', 'ш', 'а'],
    distractorPool: ['у', 'а', 'е', 'о'],
    keyMode: WordInputKeyMode.consumable,
  ),
];

abstract final class TopicWordInputFixed {
  static final Topic topic = Topic(
    id: 'word_input_fixed',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: FixedTaskDataSource([...wordInputFixed]),
    help: 'Тестування word input fixed',
    evaluation: EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    layout: TopicLayout(promptFlex: 2, interactionFlex: 3),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1500),
  );
}
