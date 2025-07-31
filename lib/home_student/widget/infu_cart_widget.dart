import 'package:flutter/material.dart';
import 'package:student_prtec/home_student/widget/state_item.dart';

class InfoCard extends StatelessWidget {
  final int totalTasks;
  final int completedTasks;
  final int bonuse;
  const InfoCard({
    required this.totalTasks,
    required this.completedTasks,
    required this.bonuse,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 114, 12, 203),
            Color.fromARGB(255, 18, 7, 93),

            Color.fromARGB(255, 23, 1, 45),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 59, 5, 128).withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(3, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          StatItem(label: 'عدد المهام', value: totalTasks.toString()),
          StatItem(label: 'بونص', value: bonuse.toString()),
          StatItem(label: 'تم الإنجاز', value: completedTasks.toString()),
        ],
      ),
    );
  }
}
