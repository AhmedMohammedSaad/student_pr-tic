import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:student_prtec/core/services/auth_service.dart';

class AdminDebugTool {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // فحص شامل لحالة مستخدم الأدمن
  static Future<void> debugAdminStatus() async {
    try {
      print('🔍 === فحص شامل لحالة مستخدم الأدمن ===');

      const adminEmail = 'ahmedsaad@gmail.com';

      // 1. فحص وجود المستخدم في قاعدة البيانات
      print('1️⃣ فحص قاعدة البيانات...');
      final userRecord = await _supabase
          .from('users')
          .select('*')
          .eq('email', adminEmail)
          .maybeSingle();

      if (userRecord != null) {
        print('✅ المستخدم موجود في قاعدة البيانات:');
        print('   📧 Email: ${userRecord['email']}');
        print('   👤 Name: ${userRecord['name']}');
        print('   🎭 Role: ${userRecord['role']}');
        print('   🆔 ID: ${userRecord['id']}');
      } else {
        print('❌ المستخدم غير موجود في قاعدة البيانات');
        return;
      }

      // 2. فحص قائمة الأدمن المعتمدين
      print('\n2️⃣ فحص قائمة الأدمن المعتمدين...');
      final isInAdminList = AuthService.isAdminEmail(adminEmail);
      print('✅ البريد في قائمة الأدمن: $isInAdminList');
      print('📋 قائمة الأدمن المعتمدين: ${AuthService.adminEmails}');

      // 3. محاولة تسجيل دخول تجريبي
      print('\n3️⃣ اختبار تسجيل الدخول...');
      try {
        final signInResponse = await _supabase.auth.signInWithPassword(
          email: adminEmail,
          password: '01142595294',
        );

        if (signInResponse.user != null) {
          print('✅ تسجيل الدخول نجح');
          print('   🆔 User ID: ${signInResponse.user!.id}');
          print('   📧 Email: ${signInResponse.user!.email}');

          // 4. فحص الصلاحيات
          print('\n4️⃣ فحص الصلاحيات...');
          final hasRole = await AuthService.hasRole('admin');
          final isRealAdmin = await AuthService.isRealAdmin();

          print('   🎭 له دور admin: $hasRole');
          print('   👑 أدمن حقيقي: $isRealAdmin');

          // تسجيل خروج
          await _supabase.auth.signOut();
        }
      } catch (authError) {
        print('❌ فشل تسجيل الدخول: $authError');
      }

      // 5. التوصيات
      print('\n🔧 === التوصيات ===');
      if (userRecord['role'] != 'admin') {
        print('⚠️  يجب تحديث الدور إلى admin في قاعدة البيانات');
      }
      if (!isInAdminList) {
        print('⚠️  يجب إضافة البريد إلى قائمة الأدمن المعتمدين');
      }
      if (userRecord['role'] == 'admin' && isInAdminList) {
        print('✅ كل شيء يبدو صحيحاً، يجب أن يعمل تسجيل الدخول');
      }
    } catch (e) {
      print('❌ خطأ في فحص حالة المستخدم: $e');
    }
  }

  // إصلاح دور المستخدم في قاعدة البيانات
  static Future<void> fixAdminRole() async {
    try {
      print('🔧 إصلاح دور المستخدم...');

      const adminEmail = 'ahmedsaad@gmail.com';

      // تحديث الدور إلى admin
      final result = await _supabase
          .from('users')
          .update({'role': 'admin'})
          .eq('email', adminEmail);

      print('✅ تم تحديث الدور إلى admin');
      print('📊 نتيجة التحديث: $result');
    } catch (e) {
      print('❌ خطأ في إصلاح الدور: $e');
    }
  }

  // إنشاء مستخدم أدمن جديد إذا لم يكن موجوداً
  static Future<void> createAdminIfNotExists() async {
    try {
      print('🔄 فحص وإنشاء مستخدم الأدمن...');

      const adminEmail = 'ahmedsaad@gmail.com';
      const adminPassword = '01142595294';
      const adminName = 'admin';

      // فحص وجود المستخدم
      final existingUser = await _supabase
          .from('users')
          .select('id, role')
          .eq('email', adminEmail)
          .maybeSingle();

      if (existingUser != null) {
        print('ℹ️ المستخدم موجود، فحص الدور...');
        if (existingUser['role'] != 'admin') {
          print('🔧 تحديث الدور إلى admin...');
          await _supabase
              .from('users')
              .update({'role': 'admin'})
              .eq('id', existingUser['id']);
          print('✅ تم تحديث الدور');
        } else {
          print('✅ الدور صحيح بالفعل');
        }
        return;
      }

      print('📝 المستخدم غير موجود، سيتم إنشاؤه...');

      // إنشاء مستخدم جديد
      final authResponse = await _supabase.auth.signUp(
        email: adminEmail,
        password: adminPassword,
      );

      if (authResponse.user != null) {
        final userId = authResponse.user!.id;
        print('✅ تم إنشاء مستخدم Auth: $userId');

        // إنشاء سجل في قاعدة البيانات
        await _supabase.from('users').insert({
          'id': userId,
          'name': adminName,
          'email': adminEmail,
          'role': 'admin',
        });

        print('🎉 تم إنشاء مستخدم الأدمن بنجاح!');
      }
    } catch (e) {
      print('❌ خطأ في إنشاء المستخدم: $e');
    }
  }
}
