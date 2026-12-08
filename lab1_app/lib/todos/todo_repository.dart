import 'package:dio/dio.dart';

import '../api/todo_api.dart';
import '../models/todo.dart';

class TodoRepository {
  TodoRepository(this._dio);

  final Dio _dio;

  Future<List<Todo>> fetchTodos() => withRetry(() async {
        final res = await _dio.get('/todos');
        return (res.data as List)
            .map((json) => Todo.fromJson(json as Map<String, dynamic>))
            .toList();
      });
}