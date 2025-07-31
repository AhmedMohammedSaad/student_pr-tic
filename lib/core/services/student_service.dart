import 'dart:ffi';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/student_model.dart';
import '../../models/specialization.dart';

class StudentService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String _tableName = 'student_progress';

  Future<Map<String, dynamic>?> getStudentProgress(String studentId) async {
    try {
      await Supabase.instance.client.auth.refreshSession();

      await _supabase.auth.refreshSession();
      final response = await _supabase
          .from(_tableName)
          .select()
          .eq('student_id', studentId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('Error fetching student progress: $e');
      return null;
    }
  }

  // Get list of all available specializations
  // List<TrackModel> get availableSpecializations => [
  //       TrackModel(id: '1', name: 'Flutter', slug: 'flutter'),
  //       TrackModel(id: '2', name: 'Frontend', slug: 'frontend'),
  //       TrackModel(id: '3', name: 'Backend C#', slug: 'backend_c'),
  //       TrackModel(id: '4', name: 'Backend Python', slug: 'backend_python'),
  // ];

  // Get all students with optional specialization filter
  Future<List<StudentProgress>> getStudent({String? track}) async {
    try {
      await Supabase.instance.client.auth.refreshSession();

      var query = Supabase.instance.client.from('student_progress').select('''
  total_tasks,
  completed_tasks,
  tasks_success_percentages,
  progress,
  bonuse,
  track:tracks!student_progress_track_id_fkey (id, name),
  user:users!student_progress_student_id_fkey (id, name, email)
''');

      if (track != null) {
        query = query.eq('track_id', track); // ← هنا تستخدم اسم العمود الصح
      }

      final response = await query;

      return (response as List)
          .map((json) => StudentProgress.fromJson(json))
          .toList();
    } catch (e) {
      print('Supabase error: $e');
      throw Exception('فشل في تحميل تقدم الطلاب: $e');
    }
  }

  // Get specializations that have students
  Future<List<String>> getActiveSpecializations() async {
    try {
      await Supabase.instance.client.auth.refreshSession();

      final response = await _supabase.rpc('get_distinct_tracks');

      return (response as List)
          .map((item) => item['track'] as String?)
          .where((track) => track != null && track.trim().isNotEmpty)
          .cast<String>()
          .toList();
    } catch (e) {
      throw Exception('فشل في تحميل المسارات النشطة: $e');
    }
  }

  // Update student evaluation
  Future<void> updateStudentEvaluation({
    required String studentId,
    required int totalTasks,
    required int completedTasks,
    required List<int> tasksSuccessPercentages,
    required num progress,
    required int bonuse,
    // required double rating,
    required String feedback,
  }) async {
    try {
      await Supabase.instance.client.auth.refreshSession();

      final data = {
        'student_id': studentId, // إضافة student_id للبيانات
        'total_tasks': totalTasks,
        'completed_tasks': completedTasks,
        'tasks_success_percentages': tasksSuccessPercentages,
        'progress': progress,
        'bonuse': bonuse,
        'feedback': feedback,
        'created_at': DateTime.now().toIso8601String(),
      };

      await _supabase
          .from('student_progress')
          .upsert(data, onConflict: 'student_id');
      print('Student evaluation updated successfully');
    } catch (e) {
      print('Supabase error: $e');
      throw Exception('فشل في تحديث بيانات الطالب: $e');
    }
  }
}
