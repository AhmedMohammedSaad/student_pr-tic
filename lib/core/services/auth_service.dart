import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // الحصول على دور المستخدم الحالي من قاعدة البيانات
  static Future<String?> getCurrentUserRole() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      print('🔍 البحث عن دور المستخدم: ${user.id}');
      print('🔍 نوع الـ user.id: ${user.id.runtimeType}');
      print('🔍 طول الـ user.id: ${user.id.length}');

      print('🔍 تنفيذ الاستعلام: SELECT role FROM users WHERE id = ${user.id}');

      final response = await _supabase
          .from('users')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();

      print('🔍 نتيجة الاستعلام: $response');

      if (response != null) {
        final role = response['role'] as String?;
        final normalizedRole = role?.toLowerCase(); // تحويل إلى حروف صغيرة
        print('✅ تم العثور على الدور: $role (محول إلى: $normalizedRole)');
        print(
          '🔍 نوع البيانات: role=${role.runtimeType}, normalizedRole=${normalizedRole.runtimeType}',
        );

        // حفظ الدور في SharedPreferences للوصول السريع
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_role', normalizedRole ?? 'student');

        return normalizedRole;
      }

      print('⚠️  لم يتم العثور على دور للمستخدم');
      return null;
    } catch (e) {
      print('❌ خطأ في الحصول على دور المستخدم: $e');
      return null;
    }
  }

  // التحقق من صحة الدور للمستخدم الحالي
  static Future<bool> hasRole(String requiredRole) async {
    try {
      final currentRole = await getCurrentUserRole();
      final isAuthorized = currentRole == requiredRole;

      print(
        '🔐 فحص الصلاحية: المطلوب=$requiredRole، الحالي=$currentRole، مسموح=$isAuthorized',
      );

      return isAuthorized;
    } catch (e) {
      print('❌ خطأ في فحص الصلاحية: $e');
      return false;
    }
  }

  // التحقق من صحة الدور من SharedPreferences (أسرع)
  static Future<bool> hasRoleFromCache(String requiredRole) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedRole = prefs.getString('user_role');

      if (cachedRole == null) {
        // إذا لم يكن محفوظ، نحصل عليه من قاعدة البيانات
        return await hasRole(requiredRole);
      }

      return cachedRole == requiredRole;
    } catch (e) {
      print('❌ خطأ في فحص الصلاحية من الكاش: $e');
      return false;
    }
  }

  // الحصول على معلومات المستخدم الكاملة
  static Future<Map<String, dynamic>?> getCurrentUserInfo() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('users')
          .select('id, name, email, role')
          .eq('id', user.id)
          .maybeSingle();

      return response;
    } catch (e) {
      print('❌ خطأ في الحصول على معلومات المستخدم: $e');
      return null;
    }
  }

  // تسجيل الخروج وتنظيف البيانات المحفوظة
  static Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_role');
      await prefs.setBool('is_logged_in', false);

      print('✅ تم تسجيل الخروج بنجاح');
    } catch (e) {
      print('❌ خطأ في تسجيل الخروج: $e');
    }
  }

  // قائمة الأدمن المسموح لهم
  static const List<String> adminEmails = [
    'ahmedsaad@gmail.com',
    'supervisor@prtec.com',
    'manager@prtec.com',
    // يمكن إضافة المزيد هنا
  ];

  // التحقق من أن البريد الإلكتروني مسموح له بدور الأدمن
  static bool isAdminEmail(String email) {
    return adminEmails.contains(email.toLowerCase());
  }

  // التحقق من أن المستخدم الحالي أدمن حقيقي
  static Future<bool> isRealAdmin() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      final userInfo = await getCurrentUserInfo();
      if (userInfo == null) return false;

      final email = userInfo['email'] as String?;
      final role = userInfo['role'] as String?;
      final normalizedRole = role?.toLowerCase();

      // يجب أن يكون الدور admin والبريد في القائمة المسموحة
      return normalizedRole == 'admin' && email != null && isAdminEmail(email);
    } catch (e) {
      print('❌ خطأ في التحقق من الأدمن: $e');
      return false;
    }
  }
}
