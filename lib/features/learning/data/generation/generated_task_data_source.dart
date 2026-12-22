import '../../domain/sources/task_data_source.dart';
import '../../domain/task_data/task_data.dart';
import 'task_data_generator.dart';

class GeneratedTaskDataSource extends TaskDataSource {
  const GeneratedTaskDataSource(this.generators);

  final List<TaskDataGenerator> generators;

  @override
  List<TaskData> getData() {
    return [for (final generator in generators) ...generator.generate()];
  }
}
// class GeneratedTaskDataSource extends TaskDataSource {
//   GeneratedTaskDataSource(this.generators);
//
//   final Map<LearningTaskType, TaskDataGenerator> generators;
//
//   @override
//   List<TaskData> getData() {
//     return [for (final generator in generators.values) ...generator.generate()];
//   }
// }

// class GeneratedTaskDataSource extends TaskDataSource {
//   GeneratedTaskDataSource(this.generator);
//
//   final TaskDataGenerator generator;
//
//   @override
//   List<TaskData> getData() {
//     return generator.generate();
//   }
// }
