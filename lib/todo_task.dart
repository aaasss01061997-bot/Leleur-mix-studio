import 'dart:convert';

@immutable
class TodoTask {
  const TodoTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final bool isCompleted;

  TodoTask copyWith({String? title, bool? isCompleted}) => TodoTask(
        id: id,
        title: title ?? this.title,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };

  factory TodoTask.fromJson(Map<String, dynamic> json) => TodoTask(
        id: json['id'] as String,
        title: json['title'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );

  static String encodeList(List<TodoTask> tasks) =>
      jsonEncode(tasks.map((task) => task.toJson()).toList());

  static List<TodoTask> decodeList(String value) => (jsonDecode(value) as List)
      .map((item) => TodoTask.fromJson(Map<String, dynamic>.from(item as Map)))
      .toList();
}
