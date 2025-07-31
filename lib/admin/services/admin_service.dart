import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:student_prtec/models/student_model.dart';

class AdminService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // تعليمات مهمة للمطور
  // ملاحظة: لتفعيل الإيميل أوتوماتيك بدون confirmation، يجب:
  // 1. في Supabase Dashboard > Authentication > Settings
  // 2. تعطيل "Enable email confirmations"
  // 3. أو استخدام Admin API مع الصلاحيات المناسبة

  // فحص حالة تأكيد الإيميل للمستخدمين
  Future<void> checkEmailConfirmationStatus() async {
    try {
      print('📧 فحص حالة تأكيد الإيميل للمستخدمين...');

      final currentUser = _supabase.auth.currentUser;
      if (currentUser != null) {
        print('👤 المستخدم الحالي:');
        print('   ID: ${currentUser.id}');
        print('   Email: ${currentUser.email}');
        print(
          '   Email Confirmed: ${currentUser.emailConfirmedAt != null ? 'نعم' : 'لا'}',
        );
        print('   Email Confirmed At: ${currentUser.emailConfirmedAt}');
        print('   ---');
      }

      // يمكن إضافة فحص المستخدمين الآخرين إذا كان لدينا صلاحيات Admin
    } catch (e) {
      print('❌ خطأ في فحص حالة تأكيد الإيميل: $e');
    }
  }

  // فحص جميع المستخدمين في قاعدة البيانات
  Future<void> debugAllUsers() async {
    try {
      print('🔍 فحص جميع المستخدمين في قاعدة البيانات...');

      final users = await _supabase
          .from('users')
          .select('id, name, email, role');

      print('📊 عدد المستخدمين: ${users.length}');

      for (int i = 0; i < users.length; i++) {
        final user = users[i];
        print('👤 مستخدم ${i + 1}:');
        print('   ID: ${user['id']} (${user['id'].runtimeType})');
        print('   Name: ${user['name']}');
        print('   Email: ${user['email']}');
        print('   Role: ${user['role']}');
        print('   ---');
      }
    } catch (e) {
      print('❌ خطأ في فحص المستخدمين: $e');
    }
  }

  // إصلاح الأدوار في قاعدة البيانات (تحويل إلى حروف صغيرة)
  Future<void> fixRolesInDatabase() async {
    try {
      print('🔧 بدء إصلاح الأدوار في قاعدة البيانات...');

      // الحصول على جميع المستخدمين
      final users = await _supabase.from('users').select('id, role');

      for (final user in users) {
        final currentRole = user['role'] as String?;
        if (currentRole != null) {
          final normalizedRole = currentRole.toLowerCase();

          if (currentRole != normalizedRole) {
            print(
              '🔄 تحديث الدور للمستخدم ${user['id']}: $currentRole → $normalizedRole',
            );

            await _supabase
                .from('users')
                .update({'role': normalizedRole})
                .eq('id', user['id']);
          }
        }
      }

      print('✅ تم إصلاح جميع الأدوار بنجاح!');
    } catch (e) {
      print('❌ خطأ في إصلاح الأدوار: $e');
    }
  }

  // Create Student
  Future<void> createStudent({
    required String name,
    required String email,
    required String password,
    required String trackId,
  }) async {
    try {
      print('🔄 بدء إنشاء طالب جديد: $email');

      // ✅ إنشاء حساب المصادقة
      print('📝 إنشاء حساب المصادقة...');
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final userId = authResponse.user?.id;
      if (userId == null) {
        print('❌ فشل في إنشاء حساب المصادقة');
        throw Exception('فشل في إنشاء المستخدم');
      }

      print('✅ تم إنشاء حساب المصادقة: $userId');
      print('🔍 نوع الـ userId: ${userId.runtimeType}');
      print('🔍 طول الـ userId: ${userId.length}');

      // ✅ تسجيل دخول فوري بعد التسجيل (لتجاوز تأكيد الإيميل)
      await _supabase.auth.signInWithPassword(email: email, password: password);

      // ✅ انتظار بسيط لتفادي تعارضات
      await Future.delayed(const Duration(milliseconds: 500));

      // ✅ إضافة بيانات المستخدم إلى جدول users
      print('📊 إضافة بيانات المستخدم...');
      final userInsertResult = await _supabase.from('users').insert({
        'id': userId,
        'name': name,
        'email': email,
        'role': 'student',
      }).select();

      print('✅ تم إضافة بيانات المستخدم: $userInsertResult');

      // ✅ انتظار آخر بسيط لتفادي rate limit
      await Future.delayed(const Duration(milliseconds: 300));

      // ✅ إنشاء سجل التقدم في جدول student_progress
      print('📈 إنشاء سجل التقدم...');
      await _supabase.from('student_progress').insert({
        'student_id': userId,
        'track_id': trackId,
        'total_tasks': 0,
        'completed_tasks': 0,
        'tasks_success_percentages': [],
        'progress': 0.0,
        'bonuse': 0,
        'feedback': '',
      });

      print('✅ تم إنشاء سجل التقدم');
      print('🎉 تم إنشاء الطالب بنجاح!');
    } catch (e) {
      print('❌ خطأ في إنشاء الطالب: $e');

      // معالجة خاصة لخطأ 429
      if (e.toString().contains('429')) {
        throw Exception(
          'تم تجاوز الحد المسموح من الطلبات. يرجى المحاولة بعد دقيقة.',
        );
      }

      // معالجة خاصة لخطأ الإيميل المكرر
      if (e.toString().contains('already') ||
          e.toString().contains('duplicate')) {
        throw Exception('هذا الإيميل مستخدم بالفعل');
      }

      throw Exception('فشل في إنشاء الطالب: ${e.toString()}');
    }
  }

  // Create Instructor
  Future<void> createInstructor({
    required String name,
    required String username,
    required String password,
    required String trackId,
  }) async {
    try {
      final email = username;
      print('🔄 بدء إنشاء معلم جديد: $email');

      // ✅ إنشاء حساب المصادقة (بدون admin)
      print('📝 إنشاء حساب المصادقة...');
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final userId = authResponse.user?.id;
      if (userId == null) {
        print('❌ فشل في إنشاء حساب المصادقة');
        throw Exception('فشل في إنشاء المستخدم');
      }

      print('✅ تم إنشاء حساب المصادقة: $userId');
      print('🔍 نوع الـ userId: ${userId.runtimeType}');
      print('🔍 طول الـ userId: ${userId.length}');

      // ✅ تسجيل دخول فوري بعد التسجيل (بدون انتظار تأكيد إيميل)
      await _supabase.auth.signInWithPassword(email: email, password: password);

      // ✅ انتظار قصير لتجنب Rate Limiting
      await Future.delayed(const Duration(milliseconds: 500));

      // ✅ إضافة بيانات المستخدم إلى جدول users
      print('📊 إضافة بيانات المستخدم...');
      final userInsertResult = await _supabase.from('users').insert({
        'id': userId, // 🔒 نفس ID اللي جه من auth
        'name': name,
        'email': email,
        'role': 'instructor',
      }).select();

      print('✅ تم إضافة بيانات المستخدم: $userInsertResult');
      print('🎉 تم إنشاء المعلم بنجاح!');

      // ✅ ربط المعلم بالمسار التدريبي
      try {
        await _supabase.from('instructors_track').insert({
          'instructor_id': userId,
          'track_id': trackId,
        });
        print('✅ تم ربط المعلم بالمسار التدريبي');
      } catch (e) {
        print('⚠️ لم يتم ربط المعلم بالمسار: $e');
      }
    } catch (e) {
      print('❌ خطأ في إنشاء المعلم: $e');

      // معالجة خاصة لخطأ 429
      if (e.toString().contains('429')) {
        throw Exception(
          'تم تجاوز الحد المسموح من الطلبات. يرجى المحاولة بعد دقيقة.',
        );
      }

      // معالجة خاصة لخطأ الإيميل المكرر
      if (e.toString().contains('already') ||
          e.toString().contains('duplicate')) {
        throw Exception('هذا الإيميل مستخدم بالفعل');
      }

      throw Exception('فشل في إنشاء المعلم: ${e.toString()}');
    }
  }

  // Get all students
  Future<List<StudentProgress>> getAllStudents() async {
    try {
      await Supabase.instance.client.auth.refreshSession();

      final response = await _supabase.from('student_progress').select('''
        total_tasks,
        completed_tasks,
        tasks_success_percentages,
        progress,
        bonuse,
        track:tracks!student_progress_track_id_fkey (id, name),
        user:users!student_progress_student_id_fkey (id, name, email)
      ''');

      return (response as List)
          .map((item) => StudentProgress.fromJson(item))
          .toList();
    } catch (e) {
      print('خطأ في تحميل الطلاب: $e');
      // إرجاع قائمة فارغة بدلاً من رمي استثناء
      return [];
    }
  }

  // Get students by track
  Future<List<StudentProgress>> getStudentsByTrack(String trackId) async {
    try {
      final response = await _supabase
          .from('student_progress')
          .select('''
        total_tasks,
        completed_tasks,
        tasks_success_percentages,
        progress,
        bonuse,
        track:tracks!student_progress_track_id_fkey (id, name),
        user:users!student_progress_student_id_fkey (id, name, email)
      ''')
          .eq('track_id', trackId);

      return (response as List)
          .map((item) => StudentProgress.fromJson(item))
          .toList();
    } catch (e) {
      print('خطأ في تحميل الطلاب حسب التخصص: $e');
      // إرجاع قائمة فارغة بدلاً من رمي استثناء
      return [];
    }
  }

  // Get all instructors
  Future<List<dynamic>> getAllInstructors() async {
    try {
      final response = await _supabase
          .from('users')
          .select('''
          id,
          name,
          email
         ''')
          .eq('role', 'instructor');

      return (response as List).map((instructor) {
        return {
          'id': instructor['id'],
          'name': instructor['name'] ?? 'غير محدد',
          'email': instructor['email'] ?? 'غير محدد',
        };
      }).toList();
    } catch (e) {
      print('❌ خطأ في تحميل المعلمين: $e');
      return [];
    }
  }

  // Get instructors by track
  Future<List<dynamic>> getInstructorsByTrack(String trackId) async {
    try {
      // First try to get from instructors table
      try {
        final response = await _supabase
            .from('instructors')
            .select('''
          id,
          name,
          username,
          track:tracks!instructors_track_id_fkey (id, name)
        ''')
            .eq('track_id', trackId);

        return (response as List).map((instructor) {
          return {
            'id': instructor['id'],
            'name': instructor['name'],
            'username': instructor['username'],
            'track_name': instructor['track']?['name'] ?? 'غير محدد',
          };
        }).toList();
      } catch (instructorTableError) {
        print('⚠️  جدول instructors غير متاح، جاري البحث في جدول users...');

        // Fallback: get instructors from users table
        final response = await _supabase
            .from('users')
            .select('''
              id,
              name,
              username,
              email,
              track:tracks!users_track_id_fkey (id, name)
            ''')
            .eq('role', 'instructor')
            .eq('track_id', trackId);

        return (response as List).map((instructor) {
          return {
            'id': instructor['id'],
            'name': instructor['name'] ?? 'غير محدد',
            'username':
                instructor['username'] ??
                instructor['email']?.split('@')[0] ??
                'غير محدد',
            'track_name': instructor['track']?['name'] ?? 'غير محدد',
          };
        }).toList();
      }
    } catch (e) {
      print('خطأ في تحميل المعلمين حسب التخصص: $e');
      // Return empty list instead of throwing
      return [];
    }
  }

  // Get student progress data
  Future<Map<String, dynamic>?> getStudentProgress(String studentId) async {
    try {
      final response = await _supabase
          .from('student_progress')
          .select('*')
          .eq('student_id', studentId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('خطأ في تحميل بيانات تقدم الطالب: $e');
      return null;
    }
  }

  // Delete student
  Future<void> deleteStudent(String studentId) async {
    try {
      // Delete from student_progress first (foreign key constraint)
      await _supabase
          .from('student_progress')
          .delete()
          .eq('student_id', studentId);

      // Delete from users table
      await _supabase.from('users').delete().eq('id', studentId);

      // Delete from auth (optional, but recommended)
      // Note: This requires admin privileges in Supabase
      print('تم حذف الطالب بنجاح: $studentId');
    } catch (e) {
      print('خطأ في حذف الطالب: $e');
      throw Exception('فشل في حذف الطالب: ${e.toString()}');
    }
  }

  // Delete instructor
  Future<void> deleteInstructor(String instructorId) async {
    try {
      // Delete from users table
      await _supabase.from('users').delete().eq('id', instructorId);

      // Delete from auth (optional, but recommended)
      // Note: This requires admin privileges in Supabase
      print('تم حذف المعلم بنجاح: $instructorId');
    } catch (e) {
      print('خطأ في حذف المعلم: $e');
      throw Exception('فشل في حذف المعلم: ${e.toString()}');
    }
  }
}
