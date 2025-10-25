import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_filter.dart';

class FilterChips extends StatelessWidget {
  const FilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: TaskFilter.values.map((filter) {
                final isSelected = taskProvider.currentFilter == filter;
                final taskCount = _getTaskCount(taskProvider, filter);

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('${filter.displayName} ($taskCount)'),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (selected) {
                      if (selected) {
                        taskProvider.setFilter(filter);
                      }
                    },
                    selectedColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                    checkmarkColor: Theme.of(
                      context,
                    ).colorScheme.onPrimaryContainer,
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  /// Gets the task count for a specific filter
  int _getTaskCount(TaskProvider taskProvider, TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return taskProvider.totalTaskCount;
      case TaskFilter.active:
        return taskProvider.activeTaskCount;
      case TaskFilter.completed:
        return taskProvider.completedTaskCount;
    }
  }
}
