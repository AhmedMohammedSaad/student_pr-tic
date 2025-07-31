import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_prtec/auth/cubit/auth_cubit.dart';
import 'package:student_prtec/core/colors.dart';
import 'package:student_prtec/core/services/auth_service.dart';
import 'package:student_prtec/home_instructors/home_instructors.dart';
import 'package:student_prtec/home_student/home_screen.dart';
import 'package:student_prtec/admin/admin_dashboard.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Animation Controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Constants
  static const double _minPasswordLength = 6;
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
  );

  final Color primaryPurple = AppColors.primary;
  final Color lightPurple = AppColors.primary.withOpacity(0.2);
  final Color backgroundPurple = const Color.fromARGB(255, 240, 240, 255);

  String selectedRole = 'instructor'; // default selected role

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Initialize animations
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
        );

    // Start animations
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double padding = size.width * 0.06;

    return BlocProvider(
      create: (context) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) async {
          if (state is LoginFailure || state is SignInWithGoogleFailure) {
            final error = (state as dynamic).error;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
            );
          } else if (state is LoginSuccess ||
              state is SignInWithGoogleSuccess) {
            // Save login state
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('onboarding_completed', true);
            await prefs.setBool('is_logged_in', true);

            if (!context.mounted) return;

            // Get the actual user role from database
            final actualRole = await AuthService.getCurrentUserRole();
            print(
              '🔍 الدور المحدد في النموذج: "$selectedRole" (${selectedRole.runtimeType})',
            );
            print(
              '🔍 الدور الفعلي من قاعدة البيانات: "$actualRole" (${actualRole.runtimeType})',
            );
            print('🔍 هل الأدوار متطابقة؟ ${selectedRole == actualRole}');
            print(
              '🔍 طول النص: selectedRole=${selectedRole.length}, actualRole=${actualRole?.length}',
            );

            // التحقق من تطابق الدور المحدد مع الدور الفعلي
            final cleanSelectedRole = selectedRole.trim().toLowerCase();
            final cleanActualRole = actualRole?.trim().toLowerCase();

            print(
              '🧹 بعد التنظيف: selectedRole="$cleanSelectedRole", actualRole="$cleanActualRole"',
            );

            if (cleanSelectedRole != cleanActualRole) {
              print(
                '❌ عدم تطابق الأدوار: المحدد=$selectedRole، الفعلي=$actualRole',
              );

              // الدور المحدد لا يتطابق مع الدور الفعلي
              String errorMessage;
              if (cleanSelectedRole == 'student') {
                errorMessage =
                    'هذا الحساب ليس حساب طالب. يرجى اختيار الدور الصحيح.';
              } else if (cleanSelectedRole == 'instructor') {
                errorMessage =
                    'هذا الحساب ليس حساب معلم. يرجى اختيار الدور الصحيح.';
              } else if (cleanSelectedRole == 'admin') {
                errorMessage =
                    'هذا الحساب ليس حساب إداري. يرجى اختيار الدور الصحيح.';
              } else {
                errorMessage =
                    'الدور المحدد غير صحيح. يرجى اختيار الدور المناسب.';
              }

              // عرض رسالة خطأ وإنهاء الجلسة
              print('🚫 إنهاء الجلسة بسبب عدم تطابق الأدوار');
              await AuthService.signOut();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(errorMessage),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 4),
                ),
              );
              return;
            }
            print(
              '✅ تطابق الأدوار: المحدد=$cleanSelectedRole، الفعلي=$cleanActualRole',
            );
            // الدور متطابق، التنقل حسب الدور
            if (cleanActualRole == 'instructor') {
              print('🎯 التنقل إلى صفحة المعلم');
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => InstructorEvaluationScreen()),
                (route) => false,
              );
            } else if (cleanActualRole == 'admin') {
              // فحص إضافي للأدمن
              final isRealAdmin = await AuthService.isRealAdmin();
              if (isRealAdmin) {
                print('🎯 التنقل إلى لوحة الإدارة');
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDashboard()),
                  (route) => false,
                );
              } else {
                // ليس أدمن حقيقي
                print('🚫 إنهاء الجلسة - ليس أدمن حقيقي');
                await AuthService.signOut();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ليس لديك صلاحيات إدارية'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            } else if (cleanActualRole == 'student') {
              print('🎯 التنقل إلى صفحة الطالب');
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const StudentHomeScreen()),
                (route) => false,
              );
            } else {
              // دور غير معروف
              await AuthService.signOut();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('دور المستخدم غير معروف'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          final cubit = context.read<AuthCubit>();

          return Scaffold(
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.background,
                    const Color(0xFF1a0033),
                    const Color(0xFF0d001a),
                  ],
                ),
              ),
              child: state is LoginLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 3,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'جاري تسجيل الدخول...',
                            style: GoogleFonts.cairo(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SafeArea(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: padding),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                const SizedBox(height: 40),

                                // Animated Header
                                FadeTransition(
                                  opacity: _fadeAnimation,
                                  child: Column(
                                    children: [
                                      // Logo
                                      Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.primary,
                                              AppColors.accent,
                                            ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withOpacity(0.3),
                                              blurRadius: 20,
                                              spreadRadius: 5,
                                            ),
                                          ],
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white.withOpacity(
                                              0.1,
                                            ),
                                          ),
                                          child: ClipOval(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white,
                                              ),
                                              child: Image.asset(
                                                'assets/prtec.png',
                                                width: 76,
                                                height: 76,
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      return Icon(
                                                        Icons.school,
                                                        size: 50,
                                                        color:
                                                            AppColors.primary,
                                                      );
                                                    },
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 30),

                                      Text(
                                        'مرحباً بعودتك!',
                                        style: GoogleFonts.cairo(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),

                                      const SizedBox(height: 10),

                                      Text(
                                        'سجل دخولك إلى PR TEC Academy',
                                        style: GoogleFonts.cairo(
                                          fontSize: 16,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 50),

                                // Animated Form
                                SlideTransition(
                                  position: _slideAnimation,
                                  child: Container(
                                    padding: const EdgeInsets.all(30),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.1),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 20,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        _buildInputField(
                                          _emailController,
                                          icon: Icons.email_outlined,
                                          hintText: "البريد الإلكتروني",
                                          validator: (val) {
                                            if (val == null || val.isEmpty) {
                                              return "يرجى إدخال البريد الإلكتروني";
                                            }
                                            if (!_emailRegex.hasMatch(val)) {
                                              return "يرجى إدخال بريد إلكتروني صحيح";
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 25),
                                        _buildInputField(
                                          _passwordController,
                                          icon: Icons.lock_outline,
                                          hintText: "كلمة المرور",
                                          isPassword: true,
                                          validator: (val) {
                                            if (val == null || val.isEmpty) {
                                              return "يرجى إدخال كلمة المرور";
                                            }
                                            if (val.length <
                                                _minPasswordLength) {
                                              return "كلمة المرور يجب أن تكون $_minPasswordLength أحرف على الأقل";
                                            }
                                            return null;
                                          },
                                        ),

                                        const SizedBox(height: 30),
                                        Text(
                                          "اختر نوع الحساب:",
                                          style: GoogleFonts.cairo(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),

                                        const SizedBox(height: 20),

                                        // Role Selection with improved design
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildRoleOption(
                                                'student',
                                                'طالب',
                                                Icons.school,
                                              ),
                                            ),
                                            const SizedBox(width: 15),
                                            Expanded(
                                              child: _buildRoleOption(
                                                'instructor',
                                                'مدرب',
                                                Icons.person,
                                              ),
                                            ),
                                            const SizedBox(width: 15),
                                            Expanded(
                                              child: _buildRoleOption(
                                                'admin',
                                                'إدمين',
                                                Icons.admin_panel_settings,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 20),
                                        // Login Button
                                        Container(
                                          width: double.infinity,
                                          height: 55,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                AppColors.primary,
                                                AppColors.accent,
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withOpacity(0.3),
                                                blurRadius: 15,
                                                offset: const Offset(0, 5),
                                              ),
                                            ],
                                          ),

                                          child: ElevatedButton(
                                            onPressed: () => _signIn(cubit),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.transparent,
                                              shadowColor: Colors.transparent,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(15),
                                              ),
                                            ),
                                            child: Text(
                                              'تسجيل الدخول',
                                              style: GoogleFonts.cairo(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  void _signIn(cubit) {
    if (_formKey.currentState!.validate()) {
      cubit.login(_emailController.text, _passwordController.text);
    }
  }

  Widget _buildRoleOption(String value, String label, IconData icon) {
    final isSelected = selectedRole == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : Colors.white.withOpacity(0.2),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : Colors.white70,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.cairo(
                color: isSelected ? AppColors.primary : Colors.white70,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller, {
    required IconData icon,
    required String hintText,
    required String? Function(String?) validator,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        validator: validator,
        style: GoogleFonts.cairo(color: Colors.white),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.cairo(color: Colors.white60),
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          errorStyle: GoogleFonts.cairo(color: Colors.red),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
