import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_prtec/core/colors.dart';
import '../core/services/student_service.dart';
import '../home_student/home_screen.dart';

class StudentEvaluationScreen extends StatefulWidget {
  final Map<String, dynamic> student;

  const StudentEvaluationScreen({super.key, required this.student});

  @override
  State<StudentEvaluationScreen> createState() =>
      _StudentEvaluationScreenState();
}

class _StudentEvaluationScreenState extends State<StudentEvaluationScreen> {
  final TextEditingController totalTasksController = TextEditingController();
  final TextEditingController completedTasksController =
      TextEditingController();
  final TextEditingController bonusController = TextEditingController();
  final TextEditingController feedbackController = TextEditingController();

  final _studentService = StudentService();
  List<TextEditingController> ratingControllers = [];
  int completedCount = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    _loadExistingProgress();
    Future.delayed(const Duration(seconds: 1), () async {
      await _loadExistingProgress();
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    });
  }

  Future<void> _loadExistingProgress() async {
    try {
      final progress = await _studentService.getStudentProgress(
        widget.student['id'],
      );
      if (progress != null) {
        setState(() {
          totalTasksController.text = (progress['total_tasks'] ?? 0).toString();
          completedTasksController.text = (progress['completed_tasks'] ?? 0)
              .toString();
          bonusController.text = (progress['bonuse'] ?? 0).toString();
          feedbackController.text = progress['feedback'] ?? '';

          // عرض الملاحظات السابقة إذا وجدت
          if (progress['feedback']?.isNotEmpty ?? false) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "الملاحظات السابقة: ${progress['feedback']}",
                  style: GoogleFonts.cairo(color: Colors.white, fontSize: 10),
                ),
                duration: const Duration(seconds: 5),
                backgroundColor: AppColors.primary,
                action: SnackBarAction(
                  label: 'إغلاق',
                  textColor: Colors.white,
                  onPressed: () {},
                ),
              ),
            );
          }

          // تحديث حقول تقييم المهام
          completedCount = progress['completed_tasks'] ?? 0;
          final percentages =
              progress['tasks_success_percentages'] as List<dynamic>? ?? [];

          ratingControllers = List.generate(
            completedCount,
            (index) => TextEditingController(
              text: index < percentages.length
                  ? percentages[index].toString()
                  : '0',
            ),
          );
        });
      }
    } catch (e) {
      print('Error loading progress: $e');
    }
  }

  void updateTaskFields(int count) {
    final oldControllers = [...ratingControllers];
    ratingControllers = List.generate(
      count,
      (index) => index < oldControllers.length
          ? oldControllers[index]
          : TextEditingController(),
    );
  }

  Future<void> _submit() async {
    try {
      final total = int.tryParse(totalTasksController.text) ?? 0;
      final completed = int.tryParse(completedTasksController.text) ?? 0;
      final bonus = int.tryParse(bonusController.text) ?? 0;
      final feedback = feedbackController.text.trim();

      final ratings = ratingControllers
          .map((c) => int.tryParse(c.text) ?? 0)
          .toList();

      // حساب متوسط التقييم
      // final averageRating = ratings.isEmpty
      // ? 0.0
      // : ratings.reduce((a, b) => a + b) / ratings.length;

      // حساب نسبة التقدم
      final progress = total == 0 ? 0.0 : (completed / total) * 100;

      await _studentService.updateStudentEvaluation(
        studentId: widget.student['id'],
        totalTasks: total,
        completedTasks: completed,
        tasksSuccessPercentages: ratings,
        progress: progress,
        bonuse: bonus,
        //   rating: averageRating,
        feedback: feedback,
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("تم حفظ التقييم بنجاح")));

        // Navigate to student screen to see the updates
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                StudentHomeScreen(studentData: widget.student),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("حدث خطأ: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        centerTitle: true,
        title: Text(
          "${widget.student['name']} تقييم الطالب",
          style: GoogleFonts.cairo(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () {
              // Navigate to student home screen with the student data
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      StudentHomeScreen(studentData: widget.student),
                ),
              );
            },
          ),
        ],
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel("عدد المهام"),
                  _buildField(totalTasksController),
                  const SizedBox(height: 12),

                  _buildLabel("عدد المهام المنجزة"),
                  _buildField(
                    completedTasksController,
                    onChanged: (val) {
                      final count = int.tryParse(val);
                      if (count != null) {
                        setState(() {
                          completedCount = count;
                          updateTaskFields(count);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  _buildLabel("البونص"),
                  _buildField(bonusController),
                  const SizedBox(height: 12),

                  _buildLabel("الملاحظات"),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: feedbackController,
                        maxLines: 3,
                        cursorColor: Colors.white,
                        style: const TextStyle(
                          color: Colors.white,
                        ), // ← هذه السطر المهم
                        decoration: InputDecoration(
                          hintText: "اكتب ملاحظاتك هنا...",
                          hintStyle: TextStyle(color: Colors.white70),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: AppColors.accent.withOpacity(0.5),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: AppColors.accent.withOpacity(0.5),
                            ),
                          ),
                        ),
                      ),

                      if (feedbackController.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "الملاحظات السابقة:",
                                style: GoogleFonts.cairo(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                feedbackController.text,
                                style: GoogleFonts.cairo(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (completedCount > 0) ...[
                    _buildLabel("تقييم كل مهمة"),
                    const SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: completedCount,
                      itemBuilder: (_, i) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: _buildField(
                            ratingControllers[i],
                            labelText: "مهمة ${i + 1} - نسبة الإنجاز %",
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],

                  Center(
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "حفظ التقييم",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildField(
    TextEditingController controller, {
    String? labelText,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: AppColors.accent.withOpacity(0.2),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.cairo(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    );
  }
}
