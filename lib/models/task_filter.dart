enum TaskFilter { all, active, completed }

extension TaskFilterExtension on TaskFilter {
  String get displayName {
    switch (this) {
      case TaskFilter.all:
        return 'All';
      case TaskFilter.active:
        return 'Active';
      case TaskFilter.completed:
        return 'Completed';
    }
  }

  TaskFilter get next {
    switch (this) {
      case TaskFilter.all:
        return TaskFilter.active;
      case TaskFilter.active:
        return TaskFilter.completed;
      case TaskFilter.completed:
        return TaskFilter.all;
    }
  }
}
