import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_prtec/auth/screen/sign_in.dart';
import 'package:student_prtec/home_instructors/home_instructors.dart';
import 'package:student_prtec/home_student/home_screen.dart';
import 'package:student_prtec/splash/onboarding.dart';
import 'package:student_prtec/admin/admin_dashboard.dart';
import 'package:student_prtec/core/app_config.dart';
import 'package:student_prtec/admin/services/admin_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize app configuration and error handling
  AppConfig.initialize();
  AppConfig.setupErrorHandling();

  await Supabase.initialize(
    url: 'https://kljzjwbtnjtsovtkbwac.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imtsanpqd2J0bmp0c292dGtid2FjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI4NTk1MTEsImV4cCI6MjA2ODQzNTUxMX0.kt8WDa_N7w9dwNtFQHFze6hZPJbK4Y0Wg1Z7V8n1ZF4',
  );

  // إصلاح الأدوار في قاعدة البيانات عند بدء التشغيل
  try {
    print('🔧 فحص وإصلاح الأدوار في قاعدة البيانات...');
    final adminService = AdminService();
    await adminService.fixRolesInDatabase();
    print('✅ تم فحص الأدوار بنجاح');
  } catch (e) {
    print('⚠️ خطأ في إصلاح الأدوار: $e');
  }

  // SharedPreferences init
  final prefs = await SharedPreferences.getInstance();
  final hasFinishedOnboarding = prefs.getBool('onboarding_completed') ?? false;
  final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final userRole = prefs.getString('user_role');

  runApp(
    MyApp(
      hasFinishedOnboarding: hasFinishedOnboarding,
      isLoggedIn: isLoggedIn,
      userRole: userRole,
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool hasFinishedOnboarding;
  final bool isLoggedIn;
  final String? userRole;

  const MyApp({
    super.key,
    required this.hasFinishedOnboarding,
    required this.isLoggedIn,
    this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PR‑TEC Academy',
      home: _getInitialScreen(),
    );
  }

  Widget _getInitialScreen() {
    if (!hasFinishedOnboarding) {
      return const OnboardingScreen();
    }

    if (!isLoggedIn) {
      return const SignIn();
    }

    // User is logged in, navigate based on role
    // Note: The role will be verified again by RoleGuard in each screen
    if (userRole == 'instructor') {
      return InstructorEvaluationScreen();
    } else if (userRole == 'admin') {
      return const AdminDashboard();
    }

    // Default to student screen
    return const StudentHomeScreen();
  }
}
