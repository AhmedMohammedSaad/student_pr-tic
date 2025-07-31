import 'package:supabase_flutter/supabase_flutter.dart';

class TrackModel {
  final String id;
  final String name;
  final String slug;

  TrackModel({required this.id, required this.name, required this.slug});

  factory TrackModel.fromJson(Map<String, dynamic> json) {
    return TrackModel(
      id: json['id'].toString(),
      name: json['name'],
      slug: json['slug'],
    );
  }

  @override
  String toString() => name;
}

Future<List<TrackModel>> fetchSpecializations() async {
  try {
    final response = await Supabase.instance.client
        .from('tracks')
        .select()
        .order('name', ascending: true);

    if (response == null) {
      throw Exception('لا توجد بيانات');
    }

    return (response as List).map((e) => TrackModel.fromJson(e)).toList();
  } catch (e) {
    print('خطأ في تحميل التخصصات: $e');
    // إنشاء قائمة تخصصات افتراضية في حالة الفشل
    return [
      TrackModel(id: '1', name: 'Flutter', slug: 'flutter'),
      TrackModel(id: '2', name: 'Frontend', slug: 'frontend'),
      TrackModel(id: '3', name: 'Backend C#', slug: 'backend_c'),
      TrackModel(id: '4', name: 'Backend Python', slug: 'backend_python'),
      TrackModel(id: '5', name: 'Mobile Development', slug: 'mobile'),
    ];
  }
}
