import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_prtec/core/colors.dart';
import 'package:student_prtec/core/widgets/role_guard.dart';
import 'package:student_prtec/home_instructors/student_evalation.dart';
import 'package:student_prtec/models/specialization.dart';
import '../models/student_model.dart';
import '../core/services/student_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InstructorEvaluationScreen extends StatefulWidget {
  const InstructorEvaluationScreen({super.key});

  @override
  State<InstructorEvaluationScreen> createState() =>
      _InstructorEvaluationScreenState();
}

class _InstructorEvaluationScreenState
    extends State<InstructorEvaluationScreen> {
  final StudentService _studentService = StudentService();
  final SupabaseClient _supabase = Supabase.instance.client;

  List<StudentProgress> _students = [];
  List<TrackModel> _tracks = [];
  TrackModel? _selectedTrack;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      setState(() => _isLoading = true);

      await _loadTracks();
      final students = await _studentService.getStudent();

      setState(() {
        _students = students;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('فشل في تحميل البيانات');
    }
  }

  Future<void> _loadTracks() async {
    final response = await _supabase
        .from('tracks') // اسم الجدول في Supabase
        .select()
        .order('name', ascending: true);

    _tracks = (response as List)
        .map((track) => TrackModel.fromJson(track))
        .toList();
  }

  Future<void> _filterStudentsByTrack(TrackModel track) async {
    try {
      setState(() {
        _isLoading = true;
        _selectedTrack = track;
      });

      final filteredStudents = await _studentService.getStudent(
        track: track.id, // استخدم الـ id من التراك
      );

      setState(() {
        _students = filteredStudents;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('فشل في فلترة الطلاب: ${e.toString()}');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      requiredRole: 'instructor',
      customErrorMessage:
          'هذه الصفحة مخصصة للمعلمين فقط.\nيجب أن تكون معلماً معتمداً للوصول إليها.',
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          title: Text(
            "تقييم الطلاب",
            style: GoogleFonts.cairo(color: AppColors.text),
          ),
          centerTitle: true,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Dropdown for track filtering
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.accent.withOpacity(0.5),
                        ),
                      ),
                      child: DropdownButton<TrackModel>(
                        isExpanded: true,
                        hint: Text(
                          'اختر التخصص',
                          style: GoogleFonts.cairo(color: AppColors.text),
                        ),
                        value: _selectedTrack,
                        underline: const SizedBox(),
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 16,
                        ),
                        dropdownColor: AppColors.background,
                        items: [
                          ..._tracks.map(
                            (track) => DropdownMenuItem<TrackModel>(
                              value: track,
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    Text(
                                      track.name,
                                      style: GoogleFonts.sahitya(
                                        color: AppColors.text,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Divider(color: AppColors.text),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) {
                            _loadInitialData();
                          } else {
                            _filterStudentsByTrack(value);
                          }
                        },
                      ),
                    ),
                  ),

                  // Students List
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _students.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final student = _students[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StudentEvaluationScreen(
                                  student: {
                                    'id': student.id,
                                    'name': student.name,
                                    'email': student.email,
                                    'specialization': student.track,
                                  },
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.accent.withOpacity(0.5),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: AppColors.text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  student.track,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.text.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
