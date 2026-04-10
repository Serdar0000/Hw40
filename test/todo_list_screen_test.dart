import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hw40/main.dart';

void main() {
  group('TodoListScreen states', () {
    testWidgets('shows empty state when todo list is empty', (
      WidgetTester tester,
    ) async {
      final FakeTodoRepository repository = FakeTodoRepository();

      await tester.pumpWidget(_buildTestApp(repository));
      await tester.pumpAndSettle();

      expect(find.text('No tasks yet'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows loading state while loading data', (
      WidgetTester tester,
    ) async {
      final Completer<List<TodoItem>> completer = Completer<List<TodoItem>>();
      final FakeTodoRepository repository = FakeTodoRepository(
        loadCompleter: completer,
      );

      await tester.pumpWidget(_buildTestApp(repository));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(<TodoItem>[const TodoItem(id: '1', title: 'Task')]);
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byKey(const ValueKey<String>('todo_item_1')), findsOneWidget);
    });

    testWidgets('shows list when data is loaded', (WidgetTester tester) async {
      final FakeTodoRepository repository = FakeTodoRepository(
        initialTodos: <TodoItem>[
          const TodoItem(id: '1', title: 'Buy milk'),
          const TodoItem(id: '2', title: 'Read book'),
        ],
      );

      await tester.pumpWidget(_buildTestApp(repository));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('todo_item_1')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('todo_item_2')), findsOneWidget);
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('Read book'), findsOneWidget);
    });
  });

  group('TodoListScreen add item', () {
    testWidgets('adds item after text input and button tap', (
      WidgetTester tester,
    ) async {
      final FakeTodoRepository repository = FakeTodoRepository();

      await tester.pumpWidget(_buildTestApp(repository));
      await tester.pumpAndSettle();

      final Finder inputField = find.byKey(const ValueKey<String>('input_field'));
      final Finder addButton = find.byKey(const ValueKey<String>('add_button'));

      expect(inputField, findsOneWidget);
      expect(addButton, findsOneWidget);

      await tester.enterText(inputField, 'New task from test');
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      // First created id in fake repository is "1", so key is predictable.
      expect(find.byKey(const ValueKey<String>('todo_item_1')), findsOneWidget);
      expect(find.text('New task from test'), findsOneWidget);
    });
  });

  group('TodoListScreen error handling', () {
    testWidgets('shows error text and SnackBar when loading fails', (
      WidgetTester tester,
    ) async {
      final FakeTodoRepository repository = FakeTodoRepository(
        throwOnLoad: true,
      );

      await tester.pumpWidget(_buildTestApp(repository));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('error_text')), findsOneWidget);
      expect(find.text('Failed to load tasks'), findsWidgets);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('TodoListScreen navigation', () {
    testWidgets('opens details screen when list item is tapped', (
      WidgetTester tester,
    ) async {
      final FakeTodoRepository repository = FakeTodoRepository(
        initialTodos: <TodoItem>[const TodoItem(id: '7', title: 'Open details')],
      );

      await tester.pumpWidget(_buildTestApp(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('todo_item_7')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('todo_details_screen')),
        findsOneWidget,
      );
      expect(find.text('Open details'), findsOneWidget);
    });
  });
}

Widget _buildTestApp(TodoRepository repository) {
  return MaterialApp(home: TodoListScreen(repository: repository));
}

class FakeTodoRepository implements TodoRepository {
  FakeTodoRepository({
    List<TodoItem>? initialTodos,
    this.loadCompleter,
    this.throwOnLoad = false,
    this.throwOnAdd = false,
  }) : _items = List<TodoItem>.from(initialTodos ?? <TodoItem>[]);

  final List<TodoItem> _items;
  final Completer<List<TodoItem>>? loadCompleter;
  final bool throwOnLoad;
  final bool throwOnAdd;

  int _counter = 1;

  @override
  Future<List<TodoItem>> loadTodos() async {
    if (throwOnLoad) {
      throw Exception('load error');
    }

    if (loadCompleter != null) {
      return loadCompleter!.future;
    }

    return List<TodoItem>.from(_items);
  }

  @override
  Future<TodoItem> addTodo(String title) async {
    if (throwOnAdd) {
      throw Exception('add error');
    }

    final TodoItem item = TodoItem(id: (_counter++).toString(), title: title);
    _items.add(item);
    return item;
  }
}
