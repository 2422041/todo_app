import 'package:flutter/material.dart';

import '../models/todo.dart'; // 作成したTodoクラス
import '../services/todo_service.dart'; // データ保存サービス
import '../widgets/todo_card.dart'; // 作成したTodoCardウィジェット
import '../screens/edit_todo_screen.dart'; // 編集画面

class TodoList extends StatefulWidget {
  const TodoList({super.key, required this.todoService});

  final TodoService todoService; // getTodos/saveTodos を呼べるように受け取ろう

  @override
  State<TodoList> createState() => TodoListState();
}

class TodoListState extends State<TodoList> {
  List<Todo> _todos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTodos(); // 起動時に端末から読み込んで表示しよう
  }

  Future<void> _loadTodos() async {
    // 端末保存から読み込んで、画面に反映しよう
    final todos = await widget.todoService.getTodos();
    setState(() {
      _todos = todos;
      _todos.sort((a, b) => a.dueDate.compareTo(b.dueDate)); // 日付順にソート
      _isLoading = false;
    });
  }

  // 追加画面から呼ばれる：リストに追加して保存まで行おう
  void addTodo(Todo newTodo) async {
    setState(() {
      _todos.add(newTodo);
      _todos.sort((a, b) => a.dueDate.compareTo(b.dueDate)); // 日付順にソート
    });
    await widget.todoService.saveTodos(_todos);
  }

  // ケバブメニューから呼ばれる：編集画面へ遷移して戻ったらリスト更新する
  Future<void> _editTodo(BuildContext context, Todo todo) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTodoScreen(
          todoService: widget.todoService,
          todo: todo,
        ),
      ),
    );
    if (updated == true) {
      await _loadTodos();
    }
  }

  //　ウィジェットが左にスワイプされたら完了として、削除して保存まで行う
  Future<void> _deleteTodoBySwipe(Todo todo) async {
    setState(() => _todos.removeWhere((t) => t.id == todo.id));
    await widget.todoService.saveTodos(_todos);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      // 読み込み中はローディング表示にしよう
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      itemCount: _todos.length,
      itemBuilder: (context, index) {
        final todo = _todos[index];
        return Dismissible(
          key: ValueKey(todo.id),
          direction: DismissDirection.startToEnd,

          background: Container(
            color: Colors.green,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 20),
            child: const Icon(Icons.check, color: Colors.white),
          ),
          
          secondaryBackground: Container(
            color: Colors.transparent,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const SizedBox.shrink(),
          ),
          confirmDismiss: (_) async => true,
          onDismissed:(direction) {
            _deleteTodoBySwipe(todo);
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TodoCard(
              todo: todo,
              onToggle: () {
                _deleteTodoBySwipe(todo); // await なし（非同期実行）
              },
              onEdit: (editTodo) => _editTodo(context, editTodo),
            ),
          ),
        );
      },
    );
  }
}