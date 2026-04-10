import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class TodoItem {
  const TodoItem({required this.id, required this.title});

  final String id;
  final String title;
}

abstract class TodoRepository {
  Future<List<TodoItem>> loadTodos();

  Future<TodoItem> addTodo(String title);
}

class InMemoryTodoRepository implements TodoRepository {
  InMemoryTodoRepository({List<TodoItem>? initialTodos})
    : _todos = List<TodoItem>.from(initialTodos ?? <TodoItem>[]);

  final List<TodoItem> _todos;
  int _counter = 1;

  @override
  Future<List<TodoItem>> loadTodos() async {
    return List<TodoItem>.from(_todos);
  }

  @override
  Future<TodoItem> addTodo(String title) async {
    final TodoItem item = TodoItem(id: (_counter++).toString(), title: title);
    _todos.add(item);
    return item;
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: TodoListScreen(
        repository: InMemoryTodoRepository(
          initialTodos: const <TodoItem>[
            TodoItem(id: '1', title: 'Buy milk'),
            TodoItem(id: '2', title: 'Finish Flutter homework'),
          ],
        ),
      ),
    );
  }
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key, required this.repository});

  final TodoRepository repository;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<TodoItem> _todos = <TodoItem>[];

  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadTodos() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final List<TodoItem> todos = await widget.repository.loadTodos();
      if (!mounted) {
        return;
      }
      setState(() {
        _todos
          ..clear()
          ..addAll(todos);
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      final String message = 'Failed to load tasks';
      setState(() {
        _error = message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _addTodo() async {
    final String title = _controller.text.trim();
    if (title.isEmpty) {
      return;
    }

    try {
      final TodoItem item = await widget.repository.addTodo(title);
      if (!mounted) {
        return;
      }
      setState(() {
        _todos.add(item);
      });
      _controller.clear();
    } catch (e) {
      if (!mounted) {
        return;
      }
      const String message = 'Failed to add task';
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todo List')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    key: const ValueKey<String>('input_field'),
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Enter task',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  key: const ValueKey<String>('add_button'),
                  onPressed: _addTodo,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Text(
          _error!,
          key: const ValueKey<String>('error_text'),
        ),
      );
    }

    if (_todos.isEmpty) {
      return const Center(child: Text('No tasks yet'));
    }

    return ListView.builder(
      itemCount: _todos.length,
      itemBuilder: (BuildContext context, int index) {
        final TodoItem todo = _todos[index];
        return ListTile(
          key: ValueKey<String>('todo_item_${todo.id}'),
          title: Text(todo.title),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TodoDetailsScreen(todo: todo),
              ),
            );
          },
        );
      },
    );
  }
}

class TodoDetailsScreen extends StatelessWidget {
  const TodoDetailsScreen({super.key, required this.todo});

  final TodoItem todo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todo Details')),
      body: Center(
        child: Column(
          key: const ValueKey<String>('todo_details_screen'),
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('Task details'),
            const SizedBox(height: 8),
            Text(todo.title),
          ],
        ),
      ),
    );
  }
}
