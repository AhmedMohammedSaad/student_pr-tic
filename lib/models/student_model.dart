class StudentProgress {
  final String id;
  final String name;
  final String email;
  final int totalTasks;
  final int completedTasks;
  final List<num> tasksSuccessPercentages;
  final double progress;
  final int bonuse;
  final String track;

  StudentProgress({
    required this.id,
    required this.name,
    required this.email,
    required this.totalTasks,
    required this.completedTasks,
    required this.tasksSuccessPercentages,
    required this.progress,
    required this.bonuse,
    required this.track,
  });
  factory StudentProgress.fromJson(Map<String, dynamic> json) {
    final user = json['user'] ?? {};
    final track = json['track_id'] ?? {};

    return StudentProgress(
      id: user['id'] ?? '',
      name: user['name'] ?? '',
      email: user['email'] ?? '',
      totalTasks: (json['total_tasks'] is int) ? json['total_tasks'] as int : 0,
      completedTasks: (json['completed_tasks'] is int)
          ? json['completed_tasks'] as int
          : 0,
      tasksSuccessPercentages:
          (json['tasks_success_percentages'] as List<dynamic>?)
              ?.map((e) => (e as num?)?.toDouble() ?? 0.0)
              .toList() ??
          [],
      progress: (json['progress'] is num)
          ? (json['progress'] as num).toDouble()
          : 0.0,
      bonuse: (json['bonuse'] is int) ? json['bonuse'] as int : 0,
      track: track['name'] ?? '',
    );
  }
}
