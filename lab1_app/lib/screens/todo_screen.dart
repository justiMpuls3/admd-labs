import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';

import '../auth/auth_service.dart';
import '../models/todo.dart';

import '../models/todo.dart';
//  I
// import '../todos/cubit/todo_cubit.dart';
// import '../todos/cubit/todo_state.dart';
//  II
import '../todos/bloc/todo_bloc.dart';
import '../todos/bloc/todo_event.dart';
import '../todos/bloc/todo_state.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _addTodo(String title) {
    if (title.trim().isEmpty) return;
    //  I
    // context.read<TodoCubit>().add(title);
    // II
    context.read<TodoBloc>().add(AddTodo(title));
    _textController.clear();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Todo'),
          content: TextField(
            controller: _textController,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Enter todo title'),
            onSubmitted: (value) {
              _addTodo(value);
              Navigator.of(context).pop();
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                _textController.clear();
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                _addTodo(_textController.text);
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(TodoState state) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = state.error;
    if (error != null) {
      return Center(child: Text(error));
    }
    if (state.todos.isEmpty) {
      return const Center(child: Text('Nothing to do yet.'));
    }
    return ListView.builder(
      itemCount: state.todos.length,
      itemBuilder: (context, index) {
        final todo = state.todos[index];
        return Dismissible(
          key: ValueKey(todo.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            final removedTodo = todo;
            final removedIndex = index;
            // I
            // final store = context.read<TodoCubit>();
            // store.remove(todo.id);
            // II
            final store = context.read<TodoBloc>();
            store.add(RemoveTodo(todo.id));

            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Removed "${removedTodo.title}"'),
                action: SnackBarAction(
                  label: 'Undo',
                  // I
                  // onPressed: () => store.restore(removedTodo, removedIndex),
                  // II
                  onPressed: () =>
                      store.add(RestoreTodo(removedTodo, removedIndex)),
                ),
              ),
            );
          },
          child: TodoTile(
            todo: todo,
            // I
            // onChanged: (_) => context.read<TodoCubit>().toggle(todo.id),
            // II
            onChanged: (_) =>
                context.read<TodoBloc>().add(ToggleTodo(todo.id)),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List'),
        actions: [
  IconButton(
    icon: const Icon(Icons.wifi_tethering),
    tooltip: 'Live Screen',
    onPressed: () => context.push('/live'),
  ),
  IconButton(
    icon: const Icon(Icons.logout),
    tooltip: 'Sign Out',
    onPressed: () => AuthService().signOut(),
  ),
],
      ),
      // I
      // body: BlocBuilder<TodoCubit, TodoState>(
      // II
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) => _buildList(state),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TodoTile extends StatelessWidget {
  final Todo todo;
  final ValueChanged<bool?> onChanged;

  const TodoTile({
    super.key,
    required this.todo,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: CheckboxListTile(
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.completed ? TextDecoration.lineThrough : null,
          ),
        ),
        value: todo.completed,
        onChanged: onChanged,
      ),
    );
  }
}