import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:chips_and_triks/theme/app_theme.dart';
import 'package:chips_and_triks/ui/home_shell.dart';
import 'package:flutter/material.dart';

/// Корневой виджет приложения.
class ChipsApp extends StatefulWidget {
  const ChipsApp({super.key});

  @override
  State<ChipsApp> createState() => _ChipsAppState();
}

class _ChipsAppState extends State<ChipsApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _cycleThemeMode() {
    setState(() {
      _themeMode = switch (_themeMode) {
        ThemeMode.system => ThemeMode.light,
        ThemeMode.light => ThemeMode.dark,
        ThemeMode.dark => ThemeMode.system,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: HomeShell(themeMode: _themeMode, onCycleThemeMode: _cycleThemeMode),
    );
  }
}