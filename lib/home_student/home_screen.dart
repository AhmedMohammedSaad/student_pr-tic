import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_prtec/core/colors.dart';
import 'package:student_prtec/home_student/widget/charts_widget.dart';
import 'package:student_prtec/home_student/widget/infu_cart_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:student_prtec/home_student/model/chart_model.dart';

class StudentHomeScreen extends StatelessWidget {
  final Map<String, dynamic>? studentData;
  const StudentHomeScreen({super.key, this.studentData});

  @override
  Widget build(BuildContext context) {
    // Get student ID either from passed data or from Supabase auth
    final studentId =
        studentData?['id'] ?? Supabase.instance.client.auth.currentUser?.id;
    final studentName = studentData?['name'];
    final size = MediaQuery.of(context).size;
    final double horizontalPadding = size.width * 0.05;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          studentName != null
              ? '$studentName تطور إنجاز'
              : 'PR TEC Academy تطور إنجاز الطالب في ',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: studentId == null
          ? Center(
              child: Text(
                'غير مسجل دخول!',
                style: GoogleFonts.cairo(color: Colors.white),
              ),
            )
          : FutureBuilder<ProgressModel?>(
              future: studentData != null
                  ? getStudentProgressForAdmin(studentId)
                  : getStudentProgress(studentId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data =
                    snapshot.data ??
                    ProgressModel(
                      bonuse: 0,
                      totalTasks: 0,
                      completedTasks: 0,
                      progress: 0,
                      progressPerTask: [],
                    );

                final List<double> rawValues = data.progressPerTask
                    .map((e) => e.toDouble())
                    .toList();

                final List<FlSpot> spots = List.generate(
                  rawValues.length,
                  (index) => FlSpot(index.toDouble(), rawValues[index]),
                );

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Info Card
                    SliverPadding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: 20,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: InfoCard(
                          bonuse: data.bonuse.toInt(),
                          totalTasks: data.totalTasks.toInt(),
                          completedTasks: data.completedTasks.toInt(),
                        ),
                      ),
                    ),

                    // Feedback Section (if exists)
                    if (data.feedback?.isNotEmpty ?? false) ...[
                      SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: 10,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.primary.withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.comment_bank_rounded,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'ملاحظات المدرب',
                                      style: GoogleFonts.cairo(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  data.feedback!,
                                  style: GoogleFonts.cairo(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],

                    // Chart Title
                    SliverPadding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: 10,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          'مخطط تقدم المهام',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    // Chart Container with horizontal scroll
                    SliverPadding(
                      padding: EdgeInsets.only(
                        left: horizontalPadding,
                        right: 0,
                        bottom: 40,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Color.fromARGB(255, 33, 7, 76),
                                offset: Offset(1, 1),
                                blurRadius: 20,
                                spreadRadius: 1,
                              ),
                            ],
                            // color: Color.fromARGB(255, 18, 7, 93),
                            borderRadius: BorderRadius.circular(16),
                          ),

                          padding: const EdgeInsets.all(5),
                          child: rawValues.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 40),
                                    child: Text(
                                      studentData != null
                                          ? 'لا توجد بيانات تقدم لهذا الطالب بعد.'
                                          : 'لا توجد بيانات متاحة بعد.',
                                      style: GoogleFonts.cairo(
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ),
                                )
                              : SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: SizedBox(
                                      height: 300,
                                      width: (data.totalTasks * 60).toDouble(),
                                      child: buildLineChart(spots),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
