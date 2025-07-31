import 'package:flutter/material.dart';
import 'package:student_prtec/core/textfiled.dart';

class TextFieldandButtonLogin extends StatelessWidget {
  const TextFieldandButtonLogin({
    super.key,
    required this.controllerGemail,
    required this.controllerPassword,
  });

  final TextEditingController controllerGemail;
  final TextEditingController controllerPassword;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 15,
      children: [
        // Text FiealdApp
        TextFiealdApp(
          controller: controllerGemail,
          hintText: 'UserName', // Hint text
        ),
        TextFiealdPassword(
          controller: controllerPassword, // Controller
          hintText: 'Password',
        ),
      ],
    );
  }
}
