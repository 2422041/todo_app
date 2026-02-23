import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../services/todo_service.dart';

class EditTodoScreen extends StatefulWidget {
  const EditTodoScreen({
    super.key,
    required this.todoService,
    required this.todo, // 編集対象のTodo
  });

  final TodoService todoService;
  final Todo todo;

  @override
  EditTodoScreenState createState() => EditTodoScreenState();
}

class EditTodoScreenState extends State<EditTodoScreen> {
  // 入力内容を取り出すための controller（TextFormField に渡して使う）
  late final TextEditingController _titleController;
  late final TextEditingController _detailController;
  late final TextEditingController _dateController;

  DateTime? _selectedDate;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isFormValid = false;

  // initState 内に追加
  bool _isImportant = false;

  @override
  void initState() {
    super.initState();
    // 既存のTodoのデータで初期化
    final todo = widget.todo;
    _titleController = TextEditingController(text: todo.title);
    _detailController = TextEditingController(text: todo.detail);
    _selectedDate = todo.dueDate;
    _dateController = TextEditingController(
      text: '${todo.dueDate.year}/${todo.dueDate.month}/${todo.dueDate.day}',
    );
    _titleController.addListener(_updateFormValid);
    _detailController.addListener(_updateFormValid);
    _dateController.addListener(_updateFormValid);
    _isImportant = todo.isImportant; // ※前回修正にあった
  }

  void _updateFormValid() {
    setState(() {
      _isFormValid = _titleController.text.isNotEmpty &&
          _detailController.text.isNotEmpty &&
          _selectedDate != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('タスクを編集'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          // 入力フォームの枠組み
          key: _formKey,
          child: Column(
            children: [
              // タイトル入力フィールド
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'タスクのタイトル',
                  hintText: '20文字以内で入力してください',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  // 入力チェック
                  if (value == null || value.isEmpty) {
                    return 'タイトルを入力してください';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16), // 余白

              // 詳細入力フィールド
              TextFormField(
                controller: _detailController,
                decoration: const InputDecoration(
                  labelText: 'タスクの詳細',
                  hintText: '入力してください',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3, // 複数行入力可能
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '詳細を入力してください';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // 📅 期日入力フィールド（DatePicker）
              TextFormField(
                controller: _dateController,
                readOnly: true, // キーボードを表示しない
                decoration: const InputDecoration(
                  labelText: '期日',
                  hintText: '年/月/日',
                  border: OutlineInputBorder(),
                ),
                onTap: () async {
                  // 日付選択ダイアログ
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      _selectedDate = picked;
                      _dateController.text =
                          '${picked.year}/${picked.month}/${picked.day}';
                    });
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '期日を選択してください';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 重要度チェックボックス
              CheckboxListTile(
                value: _isImportant,
                onChanged: (value) {
                  setState(() {
                    _isImportant = value ?? false;
                  });
                },
                title: const Text('重要'),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              const SizedBox(height: 24),

              // 更新ボタン
              ElevatedButton(
                onPressed: _isFormValid ? _saveTodo : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isFormValid
                      ? const Color.fromARGB(255, 0, 0, 255)
                      : Colors.grey.shade400,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: Text(
                  'タスクを更新',
                  style: TextStyle(
                    color: _isFormValid ? Colors.white : Colors.grey,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // タスク更新処理
  void _saveTodo() async {
    if (_formKey.currentState!.validate()) {
      // 元のTodoのIDを引き継いで更新
      final updatedTodo = widget.todo.copyWith(
        title: _titleController.text,
        detail: _detailController.text,
        dueDate: _selectedDate!,
        isImportant: _isImportant, // ← 追加
      );

      // 既存リストを読み込み → 該当IDを差し替え → 保存
      final todos = await widget.todoService.getTodos();
      final idx = todos.indexWhere((t) => t.id == updatedTodo.id);
      if (idx != -1) {
        todos[idx] = updatedTodo;
      }
      await widget.todoService.saveTodos(todos);

      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    // controllerを破棄して、メモリリークを防ごう
    _titleController.dispose();
    _detailController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 初期表示時にもバリデーション
    _updateFormValid();
  }
}