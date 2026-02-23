import 'package:uuid/uuid.dart';

class Todo{
  final String id;
  final String title;
  final String detail;
  final DateTime dueDate;
  final bool isCompleted;
  final bool isImportant; // 重要フラグ

  Todo({
    String? id,
    required this.title,
    required this.detail,
    required this.dueDate,
    this.isCompleted = false,
    this.isImportant = false, // デフォルトはfalse
  }) : id = id ?? const Uuid().v4();

  Todo copyWith({
    String? title,
    String? detail,
    DateTime? dueDate,
    bool? isCompleted,
    bool? isImportant,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      isImportant: isImportant ?? this.isImportant,
    );
  }
}