class TaskProgress {
  final String id;
  final String studentId;
  final int totalTasks;
  final int completedTasks;
  final double tasksSuccessPercentages;
  final double progress;
  final double? bonus;
  final String track;
  final DateTime lastUpdated;

  TaskProgress({
    required this.id,
    required this.studentId,
    required this.totalTasks,
    required this.completedTasks,
    required this.tasksSuccessPercentages,
    required this.progress,
    this.bonus,
    required this.track,
    required this.lastUpdated,
  });

  factory TaskProgress.fromJson(Map<String, dynamic> json) {
    final track = json['track'] ?? {};

    return TaskProgress(
      id: json['id'] as String,
      studentId: json['student_id'] as String,
      totalTasks: json['total_tasks'] as int,
      completedTasks: json['completed_tasks'] as int,
      tasksSuccessPercentages: (json['tasks_success_percentages'] as num)
          .toDouble(),
      progress: (json['progress'] as num).toDouble(),
      bonus: json['bonus'] != null ? (json['bonus'] as num).toDouble() : null,
      track: track['name'] as String,
      lastUpdated: DateTime.parse(json['last_updated'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'total_tasks': totalTasks,
      'completed_tasks': completedTasks,
      'tasks_success_percentages': tasksSuccessPercentages,
      'progress': progress,
      'bonus': bonus,
      'track_id': track,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  // Calculate completion percentage
  double get completionPercentage =>
      totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0;
}
