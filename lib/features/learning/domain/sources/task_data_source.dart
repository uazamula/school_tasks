import '../task_data/task_data.dart';

abstract class TaskDataSource {
  const TaskDataSource();

  List<TaskData> getData();
}
