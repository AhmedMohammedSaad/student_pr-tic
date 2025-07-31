// import 'package:supabase_flutter/supabase_flutter.dart';

// class CreateAdminService {
//   static final SupabaseClient _supabase = Supabase.instance.client;

//   // إنشاء مستخدم أدمن تجريبي
//   static Future<void> createTestAdmin() async {
//     try {
//       print('🔄 إنشاء مستخدم أدمن تجريبي...');

//       const adminEmail = 'ahmedsaad@gmail.com';
//       const adminPassword = '01142595294';
//       const adminName = 'admin';

//       // التحقق من وجود المستخدم أولاً
//       final existingUser = await _supabase
//           .from('users')
//           .select()
//           .eq('email', adminEmail)
//           .maybeSingle();

//       if (existingUser != null) {
//         print('✅ مستخدم الأدمن موجود بالفعل: $adminEmail');
//         // تأكد من أن الدور admin
//         if (existingUser['role'] != 'admin') {
//           print('🔧 تحديث الدور إلى admin...');
//           await _supabase
//               .from('users')
//               .update({'role': 'admin'})
//               .eq('id', existingUser['id']);
//           print('✅ تم تحديث الدور إلى admin');
//         }
//         return;
//       }

//       print('📝 المستخدم غير موجود، سيتم إنشاؤه...');

//       // إنشاء مستخدم المصادقة
//       final authResponse = await _supabase.auth.signUp(
//         email: adminEmail,
//         password: adminPassword,
//       );

//       if (authResponse.user == null) {
//         throw Exception('فشل في إنشاء مستخدم المصادقة');
//       }

//       print('✅ تم إنشاء مستخدم المصادقة: ${authResponse.user!.id}');

//       // إنشاء سجل في جدول users
//       await _supabase.from('users').insert({
//         'id': authResponse.user!.id,
//         'name': adminName,
//         'email': adminEmail,
//         'role': 'admin',
//       });

//       print('✅ تم إنشاء مستخدم الأدمن بنجاح!');
//       print('📧 البريد الإلكتروني: $adminEmail');
//       print('🔑 كلمة المرور: $adminPassword');
//       print('⚠️  تأكد من تغيير كلمة المرور بعد أول تسجيل دخول');
//     } catch (e) {
//       print('❌ خطأ في إنشاء مستخدم الأدمن: $e');
//     }
//   }

//   // إنشاء عدة مستخدمين تجريبيين
//   static Future<void> createTestUsers() async {
//     try {
//       print('🔄 إنشاء مستخدمين تجريبيين...');

//       // إنشاء أدمن فقط (المهم)
//       await createTestAdmin();

//       // تجاهل إنشاء المستخدمين الآخرين مؤقتاً لتجنب مشاكل الجلسة
//       print('ℹ️ تم تجاهل إنشاء المستخدمين الآخرين لتجنب مشاكل الجلسة');

//       print('✅ تم إنشاء المستخدمين الأساسيين!');
//     } catch (e) {
//       print('❌ خطأ في إنشاء المستخدمين التجريبيين: $e');
//     }
//   }
// }
