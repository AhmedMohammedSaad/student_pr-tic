import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:student_prtec/admin/services/admin_debug_tool.dart';
import 'package:student_prtec/admin/services/table_inspector.dart';

class DatabaseTest {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // اختبار الاتصال بقاعدة البيانات
  static Future<void> testConnection() async {
    try {
      print('🔄 اختبار الاتصال بقاعدة البيانات...');

      // فحص بنية الجداول أولاً
      await TableInspector.inspectAllTables();

      // اختبار جدول tracks
      await testTracksTable();

      // اختبار جدول users
      await testUsersTable();

      // اختبار جدول student_progress
      await testStudentProgressTable();

      // اختبار جدول instructors
      await testInstructorsTable();

      // فحص وإصلاح حالة مستخدم الأدمن
      print('\n🔍 === فحص حالة مستخدم الأدمن ===');
      await AdminDebugTool.debugAdminStatus();

      print('\n🔧 === إصلاح مستخدم الأدمن ===');
      await AdminDebugTool.createAdminIfNotExists();
      await AdminDebugTool.fixAdminRole();

      print('\n📊 === فحص نهائي ===');
      await AdminDebugTool.debugAdminStatus();

      // إنشاء المستخدمين التجريبيين الآخرين
      //await CreateAdminService.createTestUsers();

      print('\n✅ تم اختبار وإصلاح جميع الجداول بنجاح!');
    } catch (e) {
      print('❌ خطأ في اختبار قاعدة البيانات: $e');
    }
  }

  static Future<void> testTracksTable() async {
    try {
      print('🔄 اختبار جدول tracks...');
      final response = await _supabase.from('tracks').select().limit(5);
      print('✅ جدول tracks: تم العثور على ${(response as List).length} عنصر');

      if ((response as List).isNotEmpty) {
        print('   مثال: ${response[0]}');
      }
    } catch (e) {
      print('❌ خطأ في جدول tracks: $e');

      // محاولة إنشاء بيانات تجريبية
      await createSampleTracks();
    }
  }

  static Future<void> testUsersTable() async {
    try {
      print('🔄 اختبار جدول users...');
      final response = await _supabase.from('users').select().limit(5);
      print('✅ جدول users: تم العثور على ${(response as List).length} عنصر');

      // اختبار المعلمين في جدول users
      final instructors = await _supabase
          .from('users')
          .select()
          .eq('role', 'instructor')
          .limit(3);
      print('📚 المعلمين في جدول users: ${(instructors as List).length}');
    } catch (e) {
      print('❌ خطأ في جدول users: $e');
    }
  }

  static Future<void> testStudentProgressTable() async {
    try {
      print('🔄 اختبار جدول student_progress...');
      final response = await _supabase
          .from('student_progress')
          .select()
          .limit(5);
      print(
        '✅ جدول student_progress: تم العثور على ${(response as List).length} عنصر',
      );
    } catch (e) {
      print('❌ خطأ في جدول student_progress: $e');
    }
  }

  static Future<void> createSampleTracks() async {
    try {
      print('🔄 إنشاء بيانات تجريبية للتخصصات...');

      final sampleTracks = [
        {'name': 'Flutter', 'slug': 'flutter'},
        {'name': 'Frontend', 'slug': 'frontend'},
        {'name': 'Backend C#', 'slug': 'backend_c'},
        {'name': 'Backend Python', 'slug': 'backend_python'},
        {'name': 'Mobile Development', 'slug': 'mobile'},
      ];

      for (final track in sampleTracks) {
        try {
          await _supabase.from('tracks').insert(track);
          print('✅ تم إنشاء تخصص: ${track['name']}');
        } catch (e) {
          print('⚠️  فشل في إنشاء تخصص ${track['name']}: $e');
        }
      }
    } catch (e) {
      print('❌ خطأ في إنشاء البيانات التجريبية: $e');
    }
  }

  static Future<void> testInstructorsTable() async {
    try {
      print('🔄 اختبار جدول instructors...');
      final response = await _supabase.from('instructors').select().limit(5);
      print(
        '✅ جدول instructors: تم العثور على ${(response as List).length} عنصر',
      );

      if ((response as List).isNotEmpty) {
        print('   مثال: ${response[0]}');
      }
    } catch (e) {
      print('⚠️  جدول instructors غير موجود أو غير متاح: $e');
      print('   سيتم استخدام جدول users بدلاً منه');
    }
  }
}
