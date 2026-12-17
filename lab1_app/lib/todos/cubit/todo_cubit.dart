/*
 
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../api/todo_api.dart';
import '../../models/todo.dart';
import 'todo_state.dart';

class TodoCubit extends Cubit<TodoState> {
  TodoCubit() : super(const TodoState());

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    try {
      emit(TodoState(todos: await fetchTodos()));
    } catch (_) {
      emit(const TodoState(error: 'Failed to load todos'));
    }
  }

  void add(String title) {
    final clean = title.trim();
    if (clean.isEmpty) return;
    final id = state.todos.fold(0, (m, t) => max(m, t.id)) + 1;
    emit(state.copyWith(todos: [
      ...state.todos,
      Todo(userId: 1, id: id, title: clean, completed: false),
    ]));
  }

  void toggle(int id) => emit(state.copyWith(todos: [
        for (final t in state.todos)
          if (t.id == id) t.copyWith(completed: !t.completed) else t,
      ]));

  void remove(int id) => emit(state.copyWith(todos: [
        for (final t in state.todos)
          if (t.id != id) t,
      ]));

  void restore(Todo todo, int index) {
    final list = [...state.todos];
    list.insert(index, todo);
    emit(state.copyWith(todos: list));
  }
}
*/