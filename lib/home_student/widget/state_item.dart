import 'package:flutter/material.dart';
import 'package:student_prtec/core/font_helper.dart';

class StatItem extends StatelessWidget {
  final String label;
  final String value;
  const StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          textAlign: TextAlign.center,
          value,
          style: FontHelper.safeCairo(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          textAlign: TextAlign.center,
          label,
          style: FontHelper.safeCairo(
            color: Colors.white70,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
