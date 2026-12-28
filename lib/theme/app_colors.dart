import 'package:flutter/material.dart';

/// Цветовые токены приложения.
///
/// Единственное место, где хранятся hex-значения. Виджеты обращаются к
/// `Theme.of(context).colorScheme`, а не к этим константам напрямую.
abstract final class AppColors {
  // Брендовая палитра (общая для обеих тем)
  static const Color primary = Color(0xFFF5E2AB); // жёлтый акцент
  static const Color selected = Color(0xFFAA87AF); // выбранный чип
  static const Color unselectedOutline = Color(0xFFF8BED7); // обводка чипа

  // Светлая тема
  static const Color lightSurface = Color(0xFFFAF7F2);
  static const Color lightOnSurface = Color(0xFF23201E);
  static const Color lightOnSurfaceVariant = Color(0xFF6E6963);
  static const Color lightOutline = Color(0xFFE3DCD3);
  static const Color lightSearchFill = Color(0xFFF1EBE3);

  // Тёмная тема
  static const Color darkSurface = Color(0xFF212121);
  static const Color darkOnSurface = Color(0xFFF2EEE8);
  static const Color darkOnSurfaceVariant = Color(0xFFB7B1A9);
  static const Color darkOutline = Color(0xFF453F3C);
  static const Color darkSearchFill = Color(0xFF2D2A28);
}