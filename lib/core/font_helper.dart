import 'package:flutter/material.dart';

class FontHelper {
  // دالة آمنة لاستخدام خط Cairo مع fallback
  static TextStyle safeCairo({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
  }) {
    // استخدام خطوط النظام الافتراضية بدلاً من Google Fonts
    return TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontFamily: 'Roboto', // خط نظيف ومدعوم على جميع المنصات
    );
  }

  // دالة آمنة لاستخدام خط Poltawski Nowy مع fallback
  static TextStyle safePoltawskiNowy({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
  }) {
    // استخدام خطوط النظام الافتراضية بدلاً من Google Fonts
    return TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontFamily: 'Roboto', // خط نظيف ومدعوم على جميع المنصات
    );
  }
}
