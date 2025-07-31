import 'package:supabase_flutter/supabase_flutter.dart';

class TableInspector {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // فحص بنية جدول users
  static Future<void> inspectUsersTable() async {
    try {
      print('🔍 === فحص بنية جدول users ===');

      // جلب سجل واحد لرؤية الأعمدة المتاحة
      final response = await _supabase
          .from('users')
          .select('*')
          .limit(1)
          .maybeSingle();

      if (response != null) {
        print('✅ الأعمدة الموجودة في جدول users:');
        final columns = response.keys.toList();
        for (int i = 0; i < columns.length; i++) {
          final column = columns[i];
          final value = response[column];
          final type = value.runtimeType.toString();
          print('   ${i + 1}. $column ($type): $value');
        }
      } else {
        print('❌ لا توجد سجلات في جدول users');
      }
    } catch (e) {
      print('❌ خطأ في فحص جدول users: $e');
    }
  }

  // فحص جميع الجداول المهمة
  static Future<void> inspectAllTables() async {
    print('🔍 === فحص جميع الجداول ===\n');

    await inspectUsersTable();

    print('\n🔍 === فحص جدول tracks ===');
    await _inspectTable('tracks');

    print('\n🔍 === فحص جدول student_progress ===');
    await _inspectTable('student_progress');

    print('\n🔍 === فحص جدول instructors ===');
    await _inspectTable('instructors');
  }

  static Future<void> _inspectTable(String tableName) async {
    try {
      final response = await _supabase
          .from(tableName)
          .select('*')
          .limit(1)
          .maybeSingle();

      if (response != null) {
        print('✅ الأعمدة الموجودة في جدول $tableName:');
        final columns = response.keys.toList();
        for (int i = 0; i < columns.length; i++) {
          final column = columns[i];
          print('   ${i + 1}. $column');
        }
      } else {
        print('ℹ️ جدول $tableName فارغ أو غير موجود');
      }
    } catch (e) {
      print('❌ خطأ في فحص جدول $tableName: $e');
    }
  }
}
