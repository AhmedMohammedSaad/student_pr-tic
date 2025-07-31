import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/task_progress_model.dart';

class TaskProgressService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String _tableName = 'student_progress';

  // Get student's progress for all tracks
  Future<List<TaskProgress>> getStudentProgress(String studentId) async {
    try {
      final response = await _supabase
          .from(_tableName)
          .select()
          .match({'student_id': studentId})
          .order('last_updated', ascending: false);

      return (response as List)
          .map((json) => TaskProgress.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch student progress: $e');
    }
  }

  // Get student's progress for a specific track
  Future<TaskProgress?> getStudentTrackProgress(
    String studentId,
    String track,
  ) async {
    try {
      final response = await _supabase
          .from(_tableName)
          .select('*, track:tracks!track_id (name)')
          .eq('track.name', track)
          .eq('student_id', studentId)
          .single();

      return TaskProgress.fromJson(response);
    } catch (e) {
      if (e is PostgrestException && e.code == 'PGRST116') {
        return null; // No record found
      }
      throw Exception('Failed to fetch track progress: $e');
    }
  }

  // Update student's progress
  Future<void> updateProgress({
    required String studentId,
    required String track,
    required int totalTasks,
    required int completedTasks,
    required double tasksSuccessPercentages,
    required double progress,
    double? bonus,
  }) async {
    try {
      // Check if record exists
      final existing = await getStudentTrackProgress(studentId, track);

      final data = {
        'student_id': studentId,
        'track_id': track,
        'total_tasks': totalTasks,
        'completed_tasks': completedTasks,
        'tasks_success_percentages': tasksSuccessPercentages,
        'progress': progress,
        'bonus': bonus,
        'last_updated': DateTime.now().toIso8601String(),
      };

      if (existing == null) {
        // Insert new record
        await _supabase.from(_tableName).insert(data);
      } else {
        // Update existing record
        await _supabase.from(_tableName).update(data).match({
          'id': existing.id,
        });
      }
    } catch (e) {
      throw Exception('Failed to update progress: $e');
    }
  }

  // Get available tracks
  Future<List<String>> getAvailableTracks() async {
    try {
      final response = await _supabase
          .from('student_progress')
          .select('track:tracks!track_id (id, name)');

      final tracks = (response as List)
          .map((item) => item['track']['name'] as String)
          .toSet()
          .toList();

      return tracks;
    } catch (e) {
      throw Exception('Failed to fetch tracks: $e');
    }
  }

  // Calculate overall progress
  Future<double> calculateOverallProgress(String studentId) async {
    try {
      final allProgress = await getStudentProgress(studentId);

      if (allProgress.isEmpty) return 0.0;

      final totalProgress = allProgress.fold<double>(
        0.0,
        (sum, item) => sum + item.progress,
      );

      return totalProgress / allProgress.length;
    } catch (e) {
      throw Exception('Failed to calculate overall progress: $e');
    }
  }
}
