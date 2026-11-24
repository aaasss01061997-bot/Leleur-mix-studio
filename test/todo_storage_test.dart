import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:leleur_mix_studio/todo_storage.dart';
import 'package:leleur_mix_studio/todo_task.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('saves and loads tasks from local preferences', () async {
    final storage = TodoStorage();
    const tasks = <TodoTask>[
      TodoTask(id: '1', title: 'Buy groceries'),
      TodoTask(id: '2', title: 'Read a book', isCompleted: true),
    ];

    await storage.saveTasks(tasks);

    expect(await storage.loadTasks(), tasks);
  });

  test('returns an empty list when no tasks have been saved', () async {
    expect(await TodoStorage().loadTasks(), isEmpty);
  });
}
