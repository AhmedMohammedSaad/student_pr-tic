import 'package:flutter/material.dart';
import 'package:student_prtec/core/colors.dart';
import 'package:student_prtec/core/font_helper.dart';
import 'package:student_prtec/core/widgets/role_guard.dart';
import 'package:student_prtec/core/services/auth_service.dart';
import 'package:student_prtec/auth/screen/sign_in.dart';
import 'package:student_prtec/admin/widgets/create_student_form.dart';
import 'package:student_prtec/admin/widgets/create_instructor_form.dart';
import 'package:student_prtec/admin/widgets/users_list.dart';
import 'package:student_prtec/admin/services/database_test.dart';
import 'package:student_prtec/admin/services/admin_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const UsersListPage(),
    const CreateStudentForm(),
    const CreateInstructorForm(),
  ];

  final List<String> _titles = [
    'إدارة المستخدمين',
    'إضافة طالب جديد',
    'إضافة معلم جديد',
  ];

  @override
  void initState() {
    super.initState();
    // اختبار قاعدة البيانات عند بدء تشغيل صفحة الإدارة
    DatabaseTest.testConnection();
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      requiredRole: 'admin',
      customErrorMessage:
          'هذه لوحة الإدارة مخصصة للمديرين المعتمدين فقط.\nتحتاج إلى صلاحيات إدارية للوصول إليها.',
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.accent],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // Logo/Icon Section
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        _getIconForIndex(_selectedIndex),
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Title Section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'لوحة التحكم الإدارية',
                            style: FontHelper.safeCairo(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _titles[_selectedIndex],
                            style: FontHelper.safeCairo(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Actions Section
                    Row(
                      children: [
                        // Debug Users Button

                        // Logout Button
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.logout_rounded,
                              color: Colors.white,
                            ),
                            onPressed: _signOut,
                            tooltip: 'تسجيل خروج',
                            padding: const EdgeInsets.all(8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(color: AppColors.background),
          child: _pages[_selectedIndex],
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.accent],
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              backgroundColor: Colors.transparent,
              selectedItemColor: Colors.white,
              unselectedItemColor: Colors.white.withOpacity(0.6),
              selectedLabelStyle: FontHelper.safeCairo(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedLabelStyle: FontHelper.safeCairo(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: _buildModernNavIcon(
                    Icons.people_outline,
                    Icons.people,
                    0,
                  ),
                  label: 'المستخدمين',
                ),
                BottomNavigationBarItem(
                  icon: _buildModernNavIcon(
                    Icons.person_add_outlined,
                    Icons.person_add,
                    1,
                  ),
                  label: 'إضافة طالب',
                ),
                BottomNavigationBarItem(
                  icon: _buildModernNavIcon(
                    Icons.person_add_alt_outlined,
                    Icons.person_add_alt,
                    2,
                  ),
                  label: 'إضافة معلم',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0:
        return Icons.people;
      case 1:
        return Icons.person_add;
      case 2:
        return Icons.person_add_alt;
      default:
        return Icons.dashboard;
    }
  }

  Widget _buildModernNavIcon(
    IconData outlineIcon,
    IconData filledIcon,
    int index,
  ) {
    bool isSelected = _selectedIndex == index;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: isSelected
            ? Border.all(color: Colors.white.withOpacity(0.3), width: 1)
            : null,
      ),
      child: Icon(
        isSelected ? filledIcon : outlineIcon,
        size: 26,
        color: isSelected ? Colors.white : Colors.white.withOpacity(0.7),
      ),
    );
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

  // فحص حالة تأكيد الإيميل
  Future<void> _checkEmailStatus() async {
    try {
      final adminService = AdminService();
      await adminService.checkEmailConfirmationStatus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ تم فحص حالة الإيميل - شاهد الكونسول'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ خطأ في فحص حالة الإيميل: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // فحص جميع المستخدمين في قاعدة البيانات
  Future<void> _debugUsers() async {
    try {
      final adminService = AdminService();
      await adminService.debugAllUsers();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ تم فحص المستخدمين - شاهد الكونسول'),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ خطأ في فحص المستخدمين: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // إصلاح الأدوار في قاعدة البيانات
  Future<void> _fixRoles() async {
    try {
      // عرض مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('جاري إصلاح الأدوار...'),
            ],
          ),
        ),
      );

      final adminService = AdminService();
      await adminService.fixRolesInDatabase();

      if (mounted) {
        Navigator.of(context).pop(); // إغلاق مؤشر التحميل

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إصلاح جميع الأدوار بنجاح!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // إغلاق مؤشر التحميل

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ في إصلاح الأدوار: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
