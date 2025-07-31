import 'package:flutter/material.dart';
import 'package:student_prtec/core/colors.dart';
import 'package:student_prtec/core/font_helper.dart';
import 'package:student_prtec/core/services/auth_service.dart';
import 'package:student_prtec/auth/screen/sign_in.dart';

class RoleGuard extends StatefulWidget {
  final String requiredRole;
  final Widget child;
  final String? customErrorMessage;

  const RoleGuard({
    super.key,
    required this.requiredRole,
    required this.child,
    this.customErrorMessage,
  });

  @override
  State<RoleGuard> createState() => _RoleGuardState();
}

class _RoleGuardState extends State<RoleGuard> {
  bool _isLoading = true;
  bool _hasAccess = false;
  String? _currentRole;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    try {
      setState(() => _isLoading = true);

      // للأدمن، نحتاج فحص إضافي
      if (widget.requiredRole == 'admin') {
        final isRealAdmin = await AuthService.isRealAdmin();
        final currentRole = await AuthService.getCurrentUserRole();

        setState(() {
          _hasAccess = isRealAdmin;
          _currentRole = currentRole;
          _isLoading = false;
        });
      } else {
        // للأدوار الأخرى، فحص عادي
        final hasRole = await AuthService.hasRole(widget.requiredRole);
        final currentRole = await AuthService.getCurrentUserRole();

        setState(() {
          _hasAccess = hasRole;
          _currentRole = currentRole;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ خطأ في فحص الصلاحيات: $e');
      setState(() {
        _hasAccess = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                'جاري فحص الصلاحيات...',
                style: FontHelper.safeCairo(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (!_hasAccess) {
      return _buildAccessDeniedScreen();
    }

    return widget.child;
  }

  Widget _buildAccessDeniedScreen() {
    String errorMessage =
        widget.customErrorMessage ?? _getDefaultErrorMessage();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'غير مسموح',
          style: FontHelper.safeCairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // أيقونة التحذير
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.block, size: 64, color: Colors.red[400]),
              ),

              const SizedBox(height: 24),

              // رسالة الخطأ
              Text(
                'وصول غير مسموح',
                style: FontHelper.safeCairo(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              Text(
                errorMessage,
                style: FontHelper.safeCairo(
                  fontSize: 16,
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              if (_currentRole != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'دورك الحالي: $_currentRole',
                    style: FontHelper.safeCairo(
                      fontSize: 14,
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              const SizedBox(height: 32),

              // أزرار الإجراءات
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // زر الرجوع
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    label: Text(
                      'رجوع',
                      style: FontHelper.safeCairo(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[600],
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),

                  // زر تسجيل الخروج
                  ElevatedButton.icon(
                    onPressed: _signOut,
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: Text(
                      'تسجيل خروج',
                      style: FontHelper.safeCairo(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[600],
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDefaultErrorMessage() {
    switch (widget.requiredRole) {
      case 'admin':
        return 'هذه الصفحة مخصصة للإدارة فقط.\nيجب أن تكون مدير معتمد للوصول إليها.';
      case 'instructor':
        return 'هذه الصفحة مخصصة للمعلمين فقط.\nيجب أن تكون معلماً معتمداً للوصول إليها.';
      case 'student':
        return 'هذه الصفحة مخصصة للطلاب فقط.\nيجب أن تكون طالباً مسجلاً للوصول إليها.';
      default:
        return 'ليس لديك الصلاحية المطلوبة للوصول إلى هذه الصفحة.';
    }
  }

  Future<void> _signOut() async {
    try {
      await AuthService.signOut();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const SignIn()),
          (route) => false,
        );
      }
    } catch (e) {
      print('❌ خطأ في تسجيل الخروج: $e');
    }
  }
}
