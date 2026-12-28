import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:chips_and_triks/theme/app_theme.dart';
import 'package:chips_and_triks/ui/home_shell.dart';
import 'package:flutter/material.dart';

/// Корневой виджет приложения.
class ChipsApp extends StatelessWidget {
  const ChipsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}