import 'package:supabase_flutter/supabase_flutter.dart';

class EvaluationModel {
  final int week;
  final int stars;

  EvaluationModel({required this.week, required this.stars});

  factory EvaluationModel.fromJson(Map<String, dynamic> json) {
    return EvaluationModel(
      week: json['week_number'] ?? 0,
      stars: json['stars'] ?? 0,
    );
  }
}

class ProgressModel {
  final num totalTasks;
  final num completedTasks;
  final num progress;
  final num bonuse;
  final List<num> progressPerTask;
  final String? feedback;

  ProgressModel({
    required this.totalTasks,
    required this.bonuse,
    required this.completedTasks,
    required this.progress,
    required this.progressPerTask,
    this.feedback,
  });

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      totalTasks: json['total_tasks'] ?? 0,
      bonuse: json['bonuse'] ?? 0,
      completedTasks: json['completed_tasks'] ?? 0,
      progress: json['progress'] ?? 0,
      progressPerTask:
          (json['tasks_success_percentages'] as List<dynamic>?)
              ?.map((e) => (e as num?)?.toDouble() ?? 0.0)
              .toList() ??
          [],
      feedback: json['feedback'],
    );
  }
}

Future<ProgressModel?> getStudentProgress(String studentId) async {
  print('Fetching progress for student ID: $studentId');

  try {
    // Try to refresh session only if we have a current user
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser != null) {
      try {
        await Supabase.instance.client.auth.refreshSession();
      } catch (e) {
        print('Warning: Could not refresh session, proceeding anyway: $e');
      }
    }

    final response = await Supabase.instance.client
        .from('student_progress')
        .select('*')
        .eq('student_id', studentId)
        .maybeSingle(); // this returns `Map<String, dynamic>?`

    if (response == null) {
      print('No data found for student ID: $studentId');
      return null;
    }

    print('Progress data: $response');

    return ProgressModel.fromJson(response); // must expect a Map
  } catch (e) {
    print('Error fetching student progress: $e');
    return null;
  }
}

// دالة جديدة خاصة بالإدمين للحصول على بيانات تقدم الطالب
Future<ProgressModel?> getStudentProgressForAdmin(String studentId) async {
  print('Admin fetching progress for student ID: $studentId');

  try {
    final response = await Supabase.instance.client
        .from('student_progress')
        .select('*')
        .eq('student_id', studentId)
        .maybeSingle();

    if (response == null) {
      print('No data found for student ID: $studentId');
      // Return empty progress model instead of null for better UI handling
      return ProgressModel(
        bonuse: 0,
        totalTasks: 0,
        completedTasks: 0,
        progress: 0,
        progressPerTask: [],
        feedback: null,
      );
    }

    print('Admin progress data: $response');

    return ProgressModel.fromJson(response);
  } catch (e) {
    print('Error fetching student progress for admin: $e');
    // Return empty progress model instead of null for better UI handling
    return ProgressModel(
      bonuse: 0,
      totalTasks: 0,
      completedTasks: 0,
      progress: 0,
      progressPerTask: [],
      feedback: null,
    );
  }
}
