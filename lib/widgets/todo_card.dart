import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/todo.dart';

class TodoCard extends StatelessWidget {
  final Todo todo;
  final VoidCallback? onToggle;
  final Function(Todo)? onEdit; // ← 編集コールバック追加

  const TodoCard({
    super.key,
    required this.todo,
    this.onToggle,
    this.onEdit,
  });

  Color _getCardColor() {
    final now = DateTime.now();
    final daysUntilDue = todo.dueDate.difference(now).inDays;
    
    if (daysUntilDue <= 3) {
      return Colors.red; 
    } else if (daysUntilDue <= 10) {
      return Colors.orange; 
    } else {
      return Colors.blue; 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Card(
          color: _getCardColor(), 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 8,
          child: SizedBox(
            width: double.infinity,
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                    iconSize: 32,
                    icon: Icon(
                      todo.isCompleted
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      color: Colors.white,
                    ),
                    onPressed: onToggle,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          todo.title,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          todo.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          DateFormat('M月d日(E)').format(todo.dueDate),
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      
                      ],
                    ),
                  ),
                  // ← 編集ボタン（直接遷移）
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    onPressed: () => onEdit?.call(todo),
                  ),
                ],
              ),
            ),
        ),
        // 重要マーク（金色リボン）
        if (todo.isImportant)
          Positioned(
            top: 20,
            left: -20,
            child: Transform.rotate(
              angle: -0.785, // 45度回転
              child: Container(
                width: 100,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 255, 213, 0),
                ),
              ),
            ),
          ),
      ],
    );
  }
}