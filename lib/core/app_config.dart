import 'package:flutter/material.dart';

class AppConfig {
  static void initialize() {
    // تم إزالة Google Fonts لتجنب مشاكل التحميل
    // سنستخدم خطوط النظام الافتراضية
  }

  // إعداد معالج الأخطاء العام
  static void setupErrorHandling() {
    FlutterError.onError = (FlutterErrorDetails details) {
      // تجاهل أخطاء تحميل الخطوط
      if (details.exception.toString().contains('Failed to load font') ||
          details.exception.toString().contains('google_fonts')) {
        return;
      }

      // طباعة الأخطاء الأخرى
      FlutterError.presentError(details);
    };
  }
}
