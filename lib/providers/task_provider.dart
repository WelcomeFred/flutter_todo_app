import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/task_filter.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  TaskFilter _currentFilter = TaskFilter.all;
  bool _isLoading = false;

  List<Task> get tasks => _tasks;

  TaskFilter get currentFilter => _currentFilter;

  bool get isLoading => _isLoading;

  List<Task> get filteredTasks {
    switch (_currentFilter) {
      case TaskFilter.all:
        return _tasks;
      case TaskFilter.active:
        return _tasks.where((task) => !task.isCompleted).toList();
      case TaskFilter.completed:
        return _tasks.where((task) => task.isCompleted).toList();
    }
  }

  int get activeTaskCount => _tasks.where((task) => !task.isCompleted).length;

  int get completedTaskCount => _tasks.where((task) => task.isCompleted).length;

  int get totalTaskCount => _tasks.length;

  static const String _tasksKey = 'tasks';

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadTasks();
    } catch (e) {
      debugPrint('Error initializing TaskProvider: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString(_tasksKey);

      if (tasksJson != null) {
        final List<dynamic> tasksList = json.decode(tasksJson);
        _tasks = tasksList.map((json) => Task.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading tasks: $e');
      _tasks = [];
    }
  }

  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = json.encode(
        _tasks.map((task) => task.toJson()).toList(),
      );
      await prefs.setString(_tasksKey, tasksJson);
    } catch (e) {
      debugPrint('Error saving tasks: $e');
    }
  }

  Future<void> addTask({
    required String title,
    required String description,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Task title cannot be empty');
    }

    final newTask = Task.create(
      title: title.trim(),
      description: description.trim(),
    );

    _tasks.add(newTask);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> updateTask({
    required String taskId,
    String? title,
    String? description,
    bool? isCompleted,
  }) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);

    if (taskIndex == -1) {
      throw ArgumentError('Task with ID $taskId not found');
    }

    final updatedTask = _tasks[taskIndex].copyWith(
      title: title?.trim(),
      description: description?.trim(),
      isCompleted: isCompleted,
      updatedAt: DateTime.now(),
    );

    _tasks[taskIndex] = updatedTask;
    await _saveTasks();
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);

    if (taskIndex == -1) {
      throw ArgumentError('Task with ID $taskId not found');
    }

    final task = _tasks[taskIndex];
    await updateTask(taskId: taskId, isCompleted: !task.isCompleted);
  }

  Future<void> deleteTask(String taskId) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);

    if (taskIndex == -1) {
      throw ArgumentError('Task with ID $taskId not found');
    }

    _tasks.removeAt(taskIndex);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteCompletedTasks() async {
    _tasks.removeWhere((task) => task.isCompleted);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteAllTasks() async {
    _tasks.clear();
    await _saveTasks();
    notifyListeners();
  }

  void setFilter(TaskFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void cycleFilter() {
    _currentFilter = _currentFilter.next;
    notifyListeners();
  }

  Task? getTaskById(String taskId) {
    try {
      return _tasks.firstWhere((task) => task.id == taskId);
    } catch (e) {
      return null;
    }
  }

  bool get hasCompletedTasks => _tasks.any((task) => task.isCompleted);

  bool get hasActiveTasks => _tasks.any((task) => !task.isCompleted);
}
