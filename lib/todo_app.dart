import 'package:flutter/material.dart';

import 'todo_storage.dart';
import 'todo_task.dart';

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'To-do List',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5267D8)),
          useMaterial3: true,
        ),
        home: const TodoPage(),
      );
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _storage = TodoStorage();
  final _taskController = TextEditingController();
  List<TodoTask> _tasks = <TodoTask>[];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  int get _completedCount => _tasks.where((task) => task.isCompleted).length;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await _storage.loadTasks();
      if (!mounted) return;
      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load your saved tasks.';
      });
    }
  }

  Future<void> _persistTasks(List<TodoTask> updatedTasks) async {
    setState(() {
      _tasks = updatedTasks;
      _isSaving = true;
    });
    try {
      await _storage.saveTasks(updatedTasks);
    } catch (_) {
      if (mounted) _showMessage('Could not save changes. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _addTask() {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;
    final task = TodoTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
    );
    _taskController.clear();
    FocusScope.of(context).unfocus();
    _persistTasks(<TodoTask>[task, ..._tasks]);
  }

  void _toggleTask(TodoTask task, bool? isCompleted) {
    _persistTasks(_tasks
        .map((item) => item.id == task.id
            ? item.copyWith(isCompleted: isCompleted ?? false)
            : item)
        .toList());
  }

  Future<void> _editTask(TodoTask task) async {
    final controller = TextEditingController(text: task.title);

    final updatedTitle = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (value) =>
              Navigator.of(dialogContext).pop(value.trim()),
          decoration: const InputDecoration(
            labelText: 'Task',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();
    if (!mounted || updatedTitle == null) return;
    final title = updatedTitle.trim();
    if (title.isEmpty) {
      _showMessage('Task title cannot be empty.');
      return;
    }
    if (title == task.title) return;

    await _persistTasks(_tasks
        .map((item) =>
            item.id == task.id ? item.copyWith(title: title) : item)
        .toList());
  }

  Future<void> _deleteTask(TodoTask task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('“${task.title}” will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await _persistTasks(
        _tasks.where((item) => item.id != task.id).toList(),
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My To-do List'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.only(right: 20),
              child: Center(
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addTask(),
                      decoration: InputDecoration(
                        hintText: 'Add a task',
                        prefixIcon: const Icon(Icons.edit_note),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _addTask,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(52, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                children: [
                  Text(
                    '${_tasks.length - _completedCount} remaining',
                    style: theme.textTheme.titleSmall,
                  ),
                  const Spacer(),
                  Text(
                    '$_completedCount completed',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(child: _buildTaskList()),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loadError!),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _retryLoad, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_tasks.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.task_alt, size: 56, color: Colors.grey),
            SizedBox(height: 12),
            Text('Nothing on your list yet. Add a task above.'),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      itemCount: _tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final task = _tasks[index];
        return Card(
          child: ListTile(
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (value) => _toggleTask(task, value),
            ),
            title: Text(
              task.title,
              style: task.isCompleted
                  ? const TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: Colors.grey,
                    )
                  : null,
            ),
            trailing: IconButton(
              tooltip: 'Delete task',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteTask(task),
            ),
            onTap: () => _editTask(task),
          ),
        );
      },
    );
  }

  Future<void> _retryLoad() async {
    setState(() {
      _loadError = null;
      _isLoading = true;
    });
    await _loadTasks();
  }
}
