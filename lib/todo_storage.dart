import 'package:shared_preferences/shared_preferences.dart';

import 'todo_task.dart';

class TodoStorage {
  static const _storageKey = 'todo_tasks_v1';

  Future<List<TodoTask>> loadTasks() async {
    final preferences = await SharedPreferences.getInstance();
    final savedTasks = preferences.getString(_storageKey);
    if (savedTasks == null || savedTasks.isEmpty) return <TodoTask>[];
    return TodoTask.decodeList(savedTasks);
  }

  Future<void> saveTasks(List<TodoTask> tasks) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_storageKey, TodoTask.encodeList(tasks));
    if (!saved) throw StateError('Could not save tasks to local storage.');
  }
}
