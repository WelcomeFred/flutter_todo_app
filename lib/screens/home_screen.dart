import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_filter.dart';
import '../widgets/task_list.dart';
import '../widgets/filter_chips.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo App'),
        actions: [
          Consumer<TaskProvider>(
            builder: (context, taskProvider, child) {
              if (taskProvider.hasCompletedTasks) {
                return IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () =>
                      _showDeleteCompletedDialog(context, taskProvider),
                  tooltip: 'Delete completed tasks',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          if (taskProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              const FilterChips(),
              Expanded(
                child: taskProvider.filteredTasks.isEmpty
                    ? _buildEmptyState(context, taskProvider.currentFilter)
                    : TaskList(tasks: taskProvider.filteredTasks),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddTask(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, TaskFilter currentFilter) {
    String message;

    switch (currentFilter) {
      case TaskFilter.all:
        message = 'No tasks yet!';
        break;
      case TaskFilter.active:
        message = 'No active tasks!';
        break;
      case TaskFilter.completed:
        message = 'No completed tasks yet!';
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToAddTask(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const AddTaskScreen()));
  }

  void _showDeleteCompletedDialog(
    BuildContext context,
    TaskProvider taskProvider,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Completed Tasks'),
          content: Text(
            'Are you sure you want to delete all ${taskProvider.completedTaskCount} completed tasks? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                taskProvider.deleteCompletedTasks();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Completed tasks deleted')),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
